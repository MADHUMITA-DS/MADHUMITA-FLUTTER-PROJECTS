import 'package:flutter/material.dart';

void main() {
  runApp(const VideoCallApp());
}

class VideoCallApp extends StatelessWidget {
  const VideoCallApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Video Call app',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
      ),
      home: const CallHomePage(title: 'Video Call App'),
    );
  }
}

class CallHomePage extends StatefulWidget {
  const CallHomePage({super.key, required this.title});
  final String title;

  @override
  State<CallHomePage> createState() => _CallHomePageState();
}

class _CallHomePageState extends State<CallHomePage>
    with SingleTickerProviderStateMixin {
  bool inCall = false;
  bool micOn = true;
  bool camOn = true;

  String dialNumber = '';

  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(_controller);
    _slideAnimation = Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleCall() {
    if (dialNumber.isEmpty) {
      // Do not start call if number is empty
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Enter a number!')));
      return;
    }

    setState(() => inCall = !inCall);
    if (inCall) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  void _toggleMic() {
    setState(() => micOn = !micOn);
  }

  void _toggleCam() {
    setState(() => camOn = !camOn);
  }

  void _appendDigit(String digit) {
    setState(() => dialNumber += digit);
  }

  void _deleteDigit() {
    if (dialNumber.isNotEmpty) {
      setState(() => dialNumber = dialNumber.substring(0, dialNumber.length - 1));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Stack(
        children: [
          // Home screen + Dial pad
          AnimatedOpacity(
            opacity: inCall ? 0 : 1,
            duration: const Duration(milliseconds: 400),
            child: _buildHomeScreen(),
          ),

          // Call screen
          FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: inCall ? _buildCallScreen() : const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHomeScreen() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Display dial number
        Text(
          dialNumber.isEmpty ? 'Enter Number' : dialNumber,
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),

        // Dial pad
        _buildDialPad(),

        const SizedBox(height: 20),
        ElevatedButton.icon(
          icon: const Icon(Icons.video_call),
          label: const Text("Start Call"),
          onPressed: _toggleCall,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          ),
        ),
      ],
    );
  }

  Widget _buildDialPad() {
    const buttons = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['*', '0', '#'],
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: buttons.map((row) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: row.map((digit) {
            return Padding(
              padding: const EdgeInsets.all(8.0),
              child: ElevatedButton(
                onPressed: () => _appendDigit(digit),
                style: ElevatedButton.styleFrom(
                  shape: const CircleBorder(),
                  padding: const EdgeInsets.all(20),
                ),
                child: Text(
                  digit,
                  style: const TextStyle(fontSize: 20),
                ),
              ),
            );
          }).toList(),
        );
      }).toList()
        ..add(
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: _deleteDigit,
                icon: const Icon(Icons.backspace),
                iconSize: 30,
              ),
            ],
          ),
        ),
    );
  }

  Widget _buildCallScreen() {
    return Stack(
      children: [
        // Simulated remote video feed
        Container(
          color: Colors.black,
          child: const Center(
            child: Text(
              'Remote Video Stream (Mock)',
              style: TextStyle(color: Colors.white70, fontSize: 20),
            ),
          ),
        ),

        // Animated local preview (slide in)
        AnimatedPositioned(
          duration: const Duration(milliseconds: 400),
          right: camOn ? 16 : -140,
          top: 16,
          child: Container(
            width: 120,
            height: 160,
            color: Colors.grey[800],
            child: const Center(
              child: Text(
                'Local Camera',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ),
          ),
        ),

        // Bottom control bar
        Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 24.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _animatedControlButton(
                  icon: micOn ? Icons.mic : Icons.mic_off,
                  color: micOn ? Colors.white : Colors.red,
                  onPressed: _toggleMic,
                ),
                const SizedBox(width: 20),
                _animatedControlButton(
                  icon: camOn ? Icons.videocam : Icons.videocam_off,
                  color: camOn ? Colors.white : Colors.red,
                  onPressed: _toggleCam,
                ),
                const SizedBox(width: 20),
                _animatedControlButton(
                  icon: Icons.call_end,
                  color: Colors.red,
                  onPressed: _toggleCall,
                  size: 72,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _animatedControlButton({
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
    double size = 56,
  }) {
    return GestureDetector(
      onTapDown: (_) => setState(() {}),
      onTapUp: (_) => setState(() {}),
      child: AnimatedScale(
        scale: 1.0,
        duration: const Duration(milliseconds: 100),
        child: InkWell(
          onTap: onPressed,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: Colors.black54,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 30),
          ),
        ),
      ),
    );
  }
}
