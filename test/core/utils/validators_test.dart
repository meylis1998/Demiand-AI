import 'package:demiand_ai/core/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators', () {
    group('isValidEmail', () {
      test('should return true for valid emails', () {
        expect(Validators.isValidEmail('test@example.com'), true);
        expect(Validators.isValidEmail('user.name@domain.org'), true);
        expect(Validators.isValidEmail('user+tag@example.co.uk'), true);
        expect(Validators.isValidEmail('user123@test.io'), true);
      });

      test('should return false for invalid emails', () {
        expect(Validators.isValidEmail('invalid'), false);
        expect(Validators.isValidEmail('invalid@'), false);
        expect(Validators.isValidEmail('@domain.com'), false);
        expect(Validators.isValidEmail('invalid@domain'), false);
        expect(Validators.isValidEmail(''), false);
      });
    });

    group('isValidPhoneNumber', () {
      test('should return true for valid phone numbers', () {
        expect(Validators.isValidPhoneNumber('+1234567890'), true);
        expect(Validators.isValidPhoneNumber('123-456-7890'), true);
        expect(Validators.isValidPhoneNumber('(123) 456-7890'), true);
        expect(Validators.isValidPhoneNumber('+1 (123) 456-7890'), true);
      });

      test('should return false for invalid phone numbers', () {
        expect(Validators.isValidPhoneNumber('123'), false);
        expect(Validators.isValidPhoneNumber('abc'), false);
        expect(Validators.isValidPhoneNumber(''), false);
      });
    });

    group('hasUppercase', () {
      test('should return true when string contains uppercase', () {
        expect(Validators.hasUppercase('Hello'), true);
        expect(Validators.hasUppercase('hEllo'), true);
        expect(Validators.hasUppercase('HELLO'), true);
      });

      test('should return false when string has no uppercase', () {
        expect(Validators.hasUppercase('hello'), false);
        expect(Validators.hasUppercase('123'), false);
        expect(Validators.hasUppercase(''), false);
      });
    });

    group('hasLowercase', () {
      test('should return true when string contains lowercase', () {
        expect(Validators.hasLowercase('hello'), true);
        expect(Validators.hasLowercase('Hello'), true);
        expect(Validators.hasLowercase('HELLo'), true);
      });

      test('should return false when string has no lowercase', () {
        expect(Validators.hasLowercase('HELLO'), false);
        expect(Validators.hasLowercase('123'), false);
        expect(Validators.hasLowercase(''), false);
      });
    });

    group('hasDigit', () {
      test('should return true when string contains digit', () {
        expect(Validators.hasDigit('hello1'), true);
        expect(Validators.hasDigit('1hello'), true);
        expect(Validators.hasDigit('123'), true);
      });

      test('should return false when string has no digit', () {
        expect(Validators.hasDigit('hello'), false);
        expect(Validators.hasDigit('HELLO'), false);
        expect(Validators.hasDigit(''), false);
      });
    });

    group('hasSpecialChar', () {
      test('should return true when string contains special char', () {
        expect(Validators.hasSpecialChar('hello!'), true);
        expect(Validators.hasSpecialChar('pass@word'), true);
        expect(Validators.hasSpecialChar('test#123'), true);
      });

      test('should return false when string has no special char', () {
        expect(Validators.hasSpecialChar('hello'), false);
        expect(Validators.hasSpecialChar('Hello123'), false);
        expect(Validators.hasSpecialChar(''), false);
      });
    });

    group('email', () {
      test('should return null for valid email', () {
        expect(Validators.email('test@example.com'), isNull);
      });

      test('should return error for empty email', () {
        expect(Validators.email(''), 'Email is required');
        expect(Validators.email(null), 'Email is required');
      });

      test('should return error for invalid email', () {
        expect(Validators.email('invalid'), 'Please enter a valid email');
        expect(Validators.email('invalid@'), 'Please enter a valid email');
      });
    });

    group('password', () {
      test('should return null for valid password', () {
        expect(Validators.password('Password1'), isNull);
        expect(Validators.password('MySecure123'), isNull);
      });

      test('should return error for empty password', () {
        expect(Validators.password(''), 'Password is required');
        expect(Validators.password(null), 'Password is required');
      });

      test('should return error for short password', () {
        expect(
          Validators.password('Pass1'),
          'Password must be at least 8 characters',
        );
      });

      test('should return error for password without uppercase', () {
        expect(
          Validators.password('password1'),
          'Password must contain at least one uppercase letter',
        );
      });

      test('should return error for password without lowercase', () {
        expect(
          Validators.password('PASSWORD1'),
          'Password must contain at least one lowercase letter',
        );
      });

      test('should return error for password without number', () {
        expect(
          Validators.password('Password'),
          'Password must contain at least one number',
        );
      });
    });

    group('confirmPassword', () {
      test('should return null when passwords match', () {
        final validator = Validators.confirmPassword('Password1');
        expect(validator('Password1'), isNull);
      });

      test('should return error for empty confirmation', () {
        final validator = Validators.confirmPassword('Password1');
        expect(validator(''), 'Please confirm your password');
        expect(validator(null), 'Please confirm your password');
      });

      test('should return error when passwords do not match', () {
        final validator = Validators.confirmPassword('Password1');
        expect(validator('Password2'), 'Passwords do not match');
      });
    });

    group('required', () {
      test('should return null for non-empty value', () {
        expect(Validators.required('value'), isNull);
        expect(Validators.required('  value  '), isNull);
      });

      test('should return error for empty value', () {
        expect(Validators.required(''), 'This field is required');
        expect(Validators.required(null), 'This field is required');
        expect(Validators.required('   '), 'This field is required');
      });

      test('should use custom field name', () {
        expect(Validators.required('', 'Username'), 'Username is required');
      });
    });

    group('minLength', () {
      test('should return null when length meets minimum', () {
        final validator = Validators.minLength(5);
        expect(validator('hello'), isNull);
        expect(validator('hello world'), isNull);
      });

      test('should return error when length is below minimum', () {
        final validator = Validators.minLength(5);
        expect(validator('hi'), 'This field must be at least 5 characters');
        expect(validator(null), 'This field must be at least 5 characters');
      });

      test('should use custom field name', () {
        final validator = Validators.minLength(5, 'Username');
        expect(validator('hi'), 'Username must be at least 5 characters');
      });
    });

    group('maxLength', () {
      test('should return null when length is within maximum', () {
        final validator = Validators.maxLength(10);
        expect(validator('hello'), isNull);
        expect(validator(null), isNull);
      });

      test('should return error when length exceeds maximum', () {
        final validator = Validators.maxLength(5);
        expect(
          validator('hello world'),
          'This field must be at most 5 characters',
        );
      });

      test('should use custom field name', () {
        final validator = Validators.maxLength(5, 'Bio');
        expect(validator('hello world'), 'Bio must be at most 5 characters');
      });
    });

    group('phone', () {
      test('should return null for valid phone', () {
        expect(Validators.phone('+1234567890'), isNull);
        expect(Validators.phone('123-456-7890'), isNull);
      });

      test('should return error for empty phone', () {
        expect(Validators.phone(''), 'Phone number is required');
        expect(Validators.phone(null), 'Phone number is required');
      });

      test('should return error for invalid phone', () {
        expect(Validators.phone('123'), 'Please enter a valid phone number');
      });
    });

    group('url', () {
      test('should return null for valid URL', () {
        expect(Validators.url('https://example.com'), isNull);
        expect(Validators.url('http://test.org/path'), isNull);
      });

      test('should return null for empty URL (optional)', () {
        expect(Validators.url(''), isNull);
        expect(Validators.url(null), isNull);
      });

      test('should return error for invalid URL', () {
        expect(Validators.url('not-a-url'), 'Please enter a valid URL');
        expect(Validators.url('example.com'), 'Please enter a valid URL');
      });
    });

    group('numeric', () {
      test('should return null for valid numbers', () {
        expect(Validators.numeric('123'), isNull);
        expect(Validators.numeric('123.45'), isNull);
        expect(Validators.numeric('-123'), isNull);
      });

      test('should return error for empty value', () {
        expect(Validators.numeric(''), 'This field is required');
        expect(Validators.numeric(null), 'This field is required');
      });

      test('should return error for non-numeric value', () {
        expect(Validators.numeric('abc'), 'Please enter a valid number');
        expect(Validators.numeric('12abc'), 'Please enter a valid number');
      });

      test('should use custom field name', () {
        expect(Validators.numeric('', 'Price'), 'Price is required');
      });
    });

    group('integer', () {
      test('should return null for valid integers', () {
        expect(Validators.integer('123'), isNull);
        expect(Validators.integer('-456'), isNull);
      });

      test('should return error for empty value', () {
        expect(Validators.integer(''), 'This field is required');
      });

      test('should return error for non-integer value', () {
        expect(Validators.integer('123.45'), 'Please enter a valid whole number');
        expect(Validators.integer('abc'), 'Please enter a valid whole number');
      });
    });

    group('range', () {
      test('should return null for value within range', () {
        final validator = Validators.range(1, 10);
        expect(validator('5'), isNull);
        expect(validator('1'), isNull);
        expect(validator('10'), isNull);
      });

      test('should return error for empty value', () {
        final validator = Validators.range(1, 10);
        expect(validator(''), 'This field is required');
        expect(validator(null), 'This field is required');
      });

      test('should return error for non-numeric value', () {
        final validator = Validators.range(1, 10);
        expect(validator('abc'), 'Please enter a valid number');
      });

      test('should return error for value outside range', () {
        final validator = Validators.range(1, 10);
        expect(validator('0'), 'Value must be between 1 and 10');
        expect(validator('11'), 'Value must be between 1 and 10');
      });
    });

    group('combine', () {
      test('should return null when all validators pass', () {
        final validator = Validators.combine([
          Validators.required,
          Validators.minLength(3),
        ]);
        expect(validator('hello'), isNull);
      });

      test('should return first error when validation fails', () {
        final validator = Validators.combine([
          Validators.required,
          Validators.minLength(10),
        ]);
        expect(validator(''), 'This field is required');
      });

      test('should check validators in order', () {
        final validator = Validators.combine([
          Validators.required,
          Validators.minLength(10),
        ]);
        expect(
          validator('hi'),
          'This field must be at least 10 characters',
        );
      });
    });
  });
}
