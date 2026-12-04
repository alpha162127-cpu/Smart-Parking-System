import 'package:flutter/material.dart';

class DurationSliderWidget extends StatefulWidget {
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  const DurationSliderWidget({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 12,
    required this.onChanged,
  });

  @override
  State<DurationSliderWidget> createState() => _DurationSliderWidgetState();
}

class _DurationSliderWidgetState extends State<DurationSliderWidget> {
  late double _currentValue;

  @override
  void initState() {
    super.initState();
    _currentValue = widget.value.toDouble();
  }

  @override
  void didUpdateWidget(covariant DurationSliderWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _currentValue = widget.value.toDouble();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Parking duration',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1E2022),
          ),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final trackWidth = constraints.maxWidth;
            final double normalized = (_currentValue - widget.min) / (widget.max - widget.min);
            // Thumb diameter is 24, track padding roughly 12 on each side
            final double thumbX = 12 + normalized * (trackWidth - 24);

            return Column(
              children: [
                // Floating bubble with arrow pointing down
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    SizedBox(width: trackWidth, height: 34),
                    Positioned(
                      left: (thumbX - 28).clamp(0.0, trackWidth - 56.0),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF635BFF),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF635BFF).withOpacity(0.35),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Text(
                          '${_currentValue.round()} hrs',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                // Slider with custom theme
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 18,
                    activeTrackColor: const Color(0xFF635BFF),
                    inactiveTrackColor: const Color(0xFFE9ECF4),
                    thumbColor: Colors.white,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 13,
                      elevation: 4,
                      pressedElevation: 6,
                    ),
                    overlayColor: const Color(0xFF635BFF).withOpacity(0.12),
                    overlayShape: const RoundSliderOverlayShape(overlayRadius: 22),
                    trackShape: const RoundedRectSliderTrackShape(),
                  ),
                  child: Slider(
                    value: _currentValue,
                    min: widget.min.toDouble(),
                    max: widget.max.toDouble(),
                    divisions: widget.max - widget.min,
                    onChanged: (val) {
                      setState(() {
                        _currentValue = val;
                      });
                      widget.onChanged(val.round());
                    },
                  ),
                ),
                // Min / Max text
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${widget.min} hours',
                        style: const TextStyle(
                          color: Color(0xFF8A9099),
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        '${widget.max} hours',
                        style: const TextStyle(
                          color: Color(0xFF8A9099),
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
