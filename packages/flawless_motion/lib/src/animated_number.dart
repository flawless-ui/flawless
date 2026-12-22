import 'package:flawless_core/flawless_core.dart';
import 'package:flutter/widgets.dart';

import 'spring_builder.dart';

/// Smoothly interpolates numeric values (balances, KPIs, counters) using
/// physics-based spring motion.
///
/// Supports optional [fractionStyle] so financial displays can render crisp
/// integer digits paired with subtly dimmed fractional cents.
class FlawlessAnimatedNumber extends StatelessWidget {
  /// Target numeric value to display.
  final double value;

  /// Optional string prefix (for example `'$'`).
  final String prefix;

  /// Optional string suffix (for example `'%'`).
  final String suffix;

  /// Number of decimal digits displayed after the decimal separator.
  final int decimalDigits;

  /// Whether to insert thousands grouping commas into the integer part.
  final bool useGrouping;

  /// Primary text style applied to the prefix, integer part, and suffix.
  final TextStyle? style;

  /// Optional secondary style applied to the decimal separator and fraction.
  final TextStyle? fractionStyle;

  /// Optional spring specification override.
  final FlawlessSpringSpec? spring;

  /// Creates a spring-animated numeric display.
  const FlawlessAnimatedNumber({
    super.key,
    required this.value,
    this.prefix = '',
    this.suffix = '',
    this.decimalDigits = 2,
    this.useGrouping = true,
    this.style,
    this.fractionStyle,
    this.spring,
  });

  @override
  Widget build(BuildContext context) {
    final baseStyle = style ?? DefaultTextStyle.of(context).style;
    final decStyle = fractionStyle ?? baseStyle;

    return FlawlessSpringBuilder(
      target: value,
      spring: spring ?? FlawlessSpringSpec.snappy,
      builder: (context, current, _) {
        final formatted = _splitFormatted(current);
        return Text.rich(
          TextSpan(
            style: baseStyle,
            children: [
              if (prefix.isNotEmpty) TextSpan(text: prefix),
              TextSpan(text: formatted.integerPart),
              if (formatted.fractionPart.isNotEmpty)
                TextSpan(text: formatted.fractionPart, style: decStyle),
              if (suffix.isNotEmpty) TextSpan(text: suffix),
            ],
          ),
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
        );
      },
    );
  }

  _FormattedNumber _splitFormatted(double raw) {
    final isNegative = raw < 0;
    final fixed = raw.abs().toStringAsFixed(decimalDigits);
    final parts = fixed.split('.');
    final rawInt = parts.first;
    final groupedInt = useGrouping ? _groupThousands(rawInt) : rawInt;
    final integerPart = '${isNegative ? '-' : ''}$groupedInt';
    final fractionPart =
        decimalDigits > 0 && parts.length > 1 ? '.${parts[1]}' : '';
    return _FormattedNumber(
      integerPart: integerPart,
      fractionPart: fractionPart,
    );
  }

  String _groupThousands(String digits) {
    if (digits.length <= 3) return digits;
    final buffer = StringBuffer();
    final remainder = digits.length % 3;
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (i - remainder) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }
}

class _FormattedNumber {
  final String integerPart;
  final String fractionPart;

  const _FormattedNumber({
    required this.integerPart,
    required this.fractionPart,
  });
}
