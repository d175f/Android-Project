class Validators {
  Validators._();

  static String? requiredText(String? value, {String field = 'This field'}) {
    if (value == null || value.trim().isEmpty) return '$field is required';
    return null;
  }

  static double? parseAmount(String? value) {
    final String text = (value ?? '').trim().replaceAll(' ', '');
    return double.tryParse(text.replaceAll(',', '.'));
  }

  static String? budget(String? value) {
    if (value == null || value.trim().isEmpty) return 'Budget is required';
    final double? number = parseAmount(value);
    if (number == null) return 'Enter a number, for example 250000';
    if (number < 0) return 'Budget cannot be negative';
    return null;
  }

  static String? expenseAmount(String? value) {
    if (value == null || value.trim().isEmpty) return 'Amount is required';
    final double? number = parseAmount(value);
    if (number == null) return 'Enter a number, for example 15000';
    if (number <= 0) return 'Amount must be greater than 0';
    return null;
  }

  static String? timeRange(String start, String? end) {
    if (end == null) return null;
    if (end.compareTo(start) <= 0) {
      return 'End time must be later than start time';
    }
    return null;
  }
}
