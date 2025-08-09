import 'package:flutter/material.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart';
import 'dart:math';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Group Video Call App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const VideoCallScreen(),
    );
  }
}

class VideoCallScreen extends StatefulWidget {
  const VideoCallScreen({super.key});

  @override
  State<VideoCallScreen> createState() => _VideoCallScreenState();
}

class _VideoCallScreenState extends State<VideoCallScreen> {
  StreamVideo? _client;
  Call? _call;
  bool _isConnected = false;
  bool _isLoading = false;
  String? _error;

  static const String _apiKey = 'qxnh4npfd5bp'; // مفتاحك الصحيح
  static const String _callId = 'test-room';

  late final String _userId;
  late final String _userName;

  @override
  void initState() {
    super.initState();
    _generateRandomUser();
    _initializeClient();
  }

  void _generateRandomUser() {
    final random = Random();
    _userId = 'user${random.nextInt(10000)}';
    _userName = 'User ${random.nextInt(1000)}';
  }

  Future<void> _initializeClient() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      _client = StreamVideo(
        _apiKey,
        user: User(
          info: UserInfo(id: _userId, name: _userName, role: 'user'),
        ),
        userToken:
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VyX2lkIjoiJHt1c2VySWR9In0.VWnR6gJ_lQKqY5vV1sQwYC2W4DU4eDZ_z1VrCF2xBPw', // جرب Tokenless هنا
      );

      _call = _client!.makeCall(callType: StreamCallType(), id: _callId);

      await _call!.getOrCreate();
      await _call!.join();

      setState(() {
        _isConnected = true;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to connect: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  Future<void> _endCall() async {
    try {
      await _call?.leave();
      await _client?.dispose();
      setState(() {
        _isConnected = false;
        _call = null;
        _client = null;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to end call: ${e.toString()}';
      });
    }
  }

  @override
  void dispose() {
    _call?.leave();
    _client?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Group Video Call - $_userName'),
        backgroundColor: Colors.black87,
        elevation: 0,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Colors.white),
            SizedBox(height: 16),
            Text(
              'Connecting to Test Room...',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          ],
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, color: Colors.red, size: 64),
            SizedBox(height: 16),
            Text(
              _error!,
              style: TextStyle(color: Colors.red, fontSize: 16),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24),
            ElevatedButton(onPressed: _initializeClient, child: Text('Retry')),
          ],
        ),
      );
    }

    if (!_isConnected || _call == null) {
      return const Center(
        child: Text(
          'Not connected to call',
          style: TextStyle(color: Colors.white, fontSize: 16),
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.grey[900],
            ),
            child: StreamBuilder<CallState>(
              stream: _call!.state.valueStream,
              builder: (context, snapshot) {
                final callState = snapshot.data;
                final participants = callState?.callParticipants ?? [];

                if (participants.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.people_outline,
                          color: Colors.white54,
                          size: 64,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Waiting for participants...',
                          style: TextStyle(color: Colors.white54, fontSize: 18),
                        ),
                      ],
                    ),
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(8),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: participants.length == 1 ? 1 : 2,
                    childAspectRatio: 16 / 9,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: participants.length,
                  itemBuilder: (context, index) {
                    final participant = participants[index];
                    return Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.grey[800],
                      ),
                      child: Stack(
                        children: [
                          Container(
                            width: double.infinity,
                            height: double.infinity,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              gradient: LinearGradient(
                                colors: [
                                  Colors.blue.withOpacity(0.3),
                                  Colors.purple.withOpacity(0.3),
                                ],
                              ),
                            ),
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  CircleAvatar(
                                    radius: 30,
                                    backgroundColor: Colors.white24,
                                    child: Text(
                                      participant.name
                                          .substring(0, 1)
                                          .toUpperCase(),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    participant.name,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 8,
                            left: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black54,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    participant.isAudioEnabled
                                        ? Icons.mic
                                        : Icons.mic_off,
                                    color: participant.isAudioEnabled
                                        ? Colors.white
                                        : Colors.red,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(
                                    participant.isVideoEnabled
                                        ? Icons.videocam
                                        : Icons.videocam_off,
                                    color: participant.isVideoEnabled
                                        ? Colors.white
                                        : Colors.red,
                                    size: 16,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              StreamBuilder<CallState>(
                stream: _call!.state.valueStream,
                builder: (context, snapshot) {
                  final isAudioEnabled =
                      snapshot.data?.localParticipant?.isAudioEnabled ?? false;
                  return FloatingActionButton(
                    onPressed: () async {
                      await _call!.setMicrophoneEnabled(
                        enabled: !isAudioEnabled,
                      );
                    },
                    backgroundColor: isAudioEnabled ? Colors.white : Colors.red,
                    child: Icon(
                      isAudioEnabled ? Icons.mic : Icons.mic_off,
                      color: isAudioEnabled ? Colors.black : Colors.white,
                    ),
                  );
                },
              ),
              FloatingActionButton(
                onPressed: _endCall,
                backgroundColor: Colors.red,
                child: const Icon(Icons.call_end, color: Colors.white),
              ),
              StreamBuilder<CallState>(
                stream: _call!.state.valueStream,
                builder: (context, snapshot) {
                  final isVideoEnabled =
                      snapshot.data?.localParticipant?.isVideoEnabled ?? false;
                  return FloatingActionButton(
                    onPressed: () async {
                      await _call!.setCameraEnabled(enabled: !isVideoEnabled);
                    },
                    backgroundColor: isVideoEnabled ? Colors.white : Colors.red,
                    child: Icon(
                      isVideoEnabled ? Icons.videocam : Icons.videocam_off,
                      color: isVideoEnabled ? Colors.black : Colors.white,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: StreamBuilder<CallState>(
            stream: _call!.state.valueStream,
            builder: (context, snapshot) {
              final participantsCount =
                  snapshot.data?.callParticipants.length ?? 0;
              return Text(
                'Connected to Test Room • $participantsCount participant${participantsCount != 1 ? 's' : ''}',
                style: const TextStyle(color: Colors.white54, fontSize: 12),
                textAlign: TextAlign.center,
              );
            },
          ),
        ),
      ],
    );
  }
}
