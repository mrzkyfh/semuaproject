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
        child: RiveAnimation.asset(
          widget.riveAssetPath,
          fit: widget.fit,
          animations: widget.animationName == null ? const [] : [widget.animationName!],
          stateMachines: widget.stateMachineName == null ? const [] : [widget.stateMachineName!],
          placeHolder: const Center(child: Text('Loading Rive...')),
          onInit: _onRiveInit,
        ),
      ),
    );
  }

  void _onRiveInit(Artboard artboard) {
    if (widget.stateMachineName == null || widget.stateMachineInputs == null) return;

    final controller = StateMachineController.fromArtboard(
      artboard,
      widget.stateMachineName!,
      onStateChange: (String stateMachineName, String stateName) {
        debugPrint('Rive state changed: $stateMachineName -> $stateName');
      },
    );

    if (controller == null) {
      debugPrint('Rive state machine not found: ${widget.stateMachineName}');
      return;
    }

    artboard.addController(controller);
    debugPrint('Rive state machine initialized: ${widget.stateMachineName}');

    for (final entry in widget.stateMachineInputs!.entries) {
      final input = controller.findInput(entry.key);
      if (input == null) {
        debugPrint('Rive input not found: ${entry.key}');
        continue;
      }
      final value = entry.value;
      if (input is SMITrigger && value == true) {
        input.fire();
        debugPrint('Fired trigger input: ${entry.key}');
      } else if (input is SMIBool && value is bool) {
        input.value = value;
        debugPrint('Set bool input: ${entry.key} = $value');
      } else if (input is SMINumber && value is num) {
        input.value = value.toDouble();
        debugPrint('Set number input: ${entry.key} = $value');
      } else {
        debugPrint('Rive input type mismatch for ${entry.key}: ${value.runtimeType}');
      }
    }
  }
}
