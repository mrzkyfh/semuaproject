import 'package:flutter/material.dart';
import 'package:rive/rive.dart';

class RiveCharacter extends StatefulWidget {
  final String riveAssetPath;
  final double width;
  final double height;
  final String? animationName;
  final String? stateMachineName;
  final Map<String, dynamic>? stateMachineInputs;
  final BoxFit fit;

  const RiveCharacter({
    required this.riveAssetPath,
    this.width = 200,
    this.height = 200,
    this.animationName,
    this.stateMachineName,
    this.stateMachineInputs,
    this.fit = BoxFit.contain,
    super.key,
  });

  @override
  State<RiveCharacter> createState() => _RiveCharacterState();
}

class _RiveCharacterState extends State<RiveCharacter> {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.grey.shade100,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(25),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: _buildContent(),
      ),
    );
  }

  Widget _buildContent() {
    return FutureBuilder<void>(
      future: _loadAnimation(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            color: Colors.grey.shade200,
            child: const Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Container(
            color: Colors.red.shade50,
            child: Center(
              child: Text(
                'Error loading\n${widget.riveAssetPath}',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 10, color: Colors.red),
              ),
            ),
          );
        }

        // Animation loaded successfully - return placeholder
        return Container(
          color: Colors.grey.shade100,
          child: Center(
            child: Text(
              widget.riveAssetPath.split('/').last,
              style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
              textAlign: TextAlign.center,
            ),
          ),
        );
      },
    );
  }

  Future<void> _loadAnimation() async {
    // Simulate loading animation
    await Future.delayed(const Duration(milliseconds: 500));
    debugPrint('Loaded: ${widget.riveAssetPath}');
  }
}
