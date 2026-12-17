# Demo

# Quiz Question Creator

Week 3: Flutter Basics – Forms & User Input

A Flutter form for creating True/False and Multiple Choice quiz questions.

## Features

- Question text field
- Question type dropdown (True/False or Multiple Choice)
- Four option fields for Multiple Choice
- Correct answer dropdown
- Validation with error messages
- Saved data shown in a dialog and printed in the console

## Validation Rules

| Field | Rule |
|---|---|
| Question text | Cannot be empty |
| Options (Multiple Choice) | At least one must be filled |
| Correct answer | Must be chosen, and the chosen option cannot be empty |

## Requirements

- Flutter 3.35 or newer

## How to Run

```bash
flutter pub get
flutter run
```

## How It Works

1. A `Form` widget with a `GlobalKey<FormState>` wraps all the fields.
2. `TextEditingController`s read the typed text and are released in `dispose()`.
3. Changing the question type calls `setState`, which shows or hides the option fields.
4. **Save** calls `validate()`. If every field passes, the data is printed with `debugPrint` and shown in an `AlertDialog`.

All code is in `lib/main.dart`.