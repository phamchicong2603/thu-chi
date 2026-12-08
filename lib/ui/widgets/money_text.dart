import 'package:flutter/material.dart';

import '../format.dart';
import '../theme.dart';

class MoneyText extends StatelessWidget {
  const MoneyText(
    this.value, {
    super.key,
    this.income,
    this.style,
    this.signed = false,
  });

  final num value;
  final bool? income;
  final TextStyle? style;
  final bool signed;

  @override
  Widget build(BuildContext context) {
    final isIncome = income ?? value >= 0;
    final color = isIncome ? AppTheme.income : AppTheme.expense;
    final prefix = signed
        ? (isIncome ? '+' : '-')
        : (value < 0 ? '-' : '');
    return Text(
      '$prefix${formatMoney(value.abs())}',
      style: (style ?? Theme.of(context).textTheme.titleMedium)?.copyWith(
        color: color,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}
