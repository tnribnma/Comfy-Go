class Validators {
  Validators._();

  static final RegExp _emailPattern = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');

  static String? name(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Please enter your name';
    if (text.length < 2) return 'Name looks a little short';
    if (text.length > 60) return 'Name must be under 60 characters';
    return null;
  }

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Please enter your email';
    if (!_emailPattern.hasMatch(text)) {
      return 'Enter a valid email, like you@example.com';
    }
    return null;
  }

  static String? password(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return 'Please enter your password';
    if (text.length < 8) return 'Use at least 8 characters';
    if (!text.contains(RegExp(r'[A-Za-z]')) || !text.contains(RegExp(r'\d'))) {
      return 'Include at least one letter and one number';
    }
    return null;
  }

  static String? loginPassword(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return 'Please enter your password';
    if (text.length < 8) return 'Use at least 8 characters';
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) return 'Please confirm your password';
    if (value != original) return 'Passwords do not match';
    return null;
  }

  static String? tripTitle(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Give your trip a name';
    if (text.length < 3) return 'Trip name is too short';
    if (text.length > 60) return 'Keep the trip name under 60 characters';
    return null;
  }

  static String? destination(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Choose where you are going';
    }
    return null;
  }

  static String? dateRange(DateTime? start, DateTime? end) {
    if (start == null || end == null) return 'Pick your travel dates';
    if (end.isBefore(start)) return 'The end date must be after the start date';
    return null;
  }

  static String? notes(String? value) {
    if (value != null && value.length > 500) {
      return 'Keep notes under 500 characters';
    }
    return null;
  }

  static String? activityTitle(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'What are you planning to do?';
    if (text.length > 80) return 'Keep it under 80 characters';
    return null;
  }

  static String? activityDate(DateTime? value) {
    if (value == null) return 'Choose a day for this activity';
    return null;
  }

  static String? journalTitle(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Give this entry a title';
    if (text.length > 80) return 'Keep it under 80 characters';
    return null;
  }

  static String? journalBody(String? value) {
    if (value != null && value.length > 4000) {
      return 'Keep journal entries under 4000 characters';
    }
    return null;
  }

  static String? expenseTitle(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'What was this expense for?';
    if (text.length > 80) return 'Keep it under 80 characters';
    return null;
  }

  static String? amount(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Enter an amount';
    final parsed = double.tryParse(text);
    if (parsed == null) return 'Enter a valid number';
    if (parsed <= 0) return 'Amount must be greater than zero';
    return null;
  }
}
