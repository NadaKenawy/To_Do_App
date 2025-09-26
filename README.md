# To Do App

A simple and elegant task management app built with Flutter. Keep track of your daily tasks with a clean, modern interface.

## Features

- **Simple Task Management**: Create, edit, and delete tasks easily
- **Task Completion**: Mark tasks as complete or incomplete
- **Clean Interface**: Modern, minimal design that's easy to use
- **Local Storage**: All your tasks are saved locally on your device
- **Task Details**: View and edit detailed information for each task

## Screenshots

The app features a clean, modern design with:
- Main screen showing all your tasks
- Easy task creation with title and description
- Task completion tracking
- Detailed task view with editing capabilities

## Getting Started

### Prerequisites

- Flutter SDK (3.0 or higher)
- Dart SDK (3.0 or higher)

### Installation

1. Clone the repository:
```bash
git clone https://github.com/yourusername/To Do App.git
cd To Do App
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
flutter run
```

## Usage

1. **Adding Tasks**: Tap the + button to create a new task
2. **Completing Tasks**: Tap the circle next to any task to mark it complete
3. **Editing Tasks**: Tap on a task to view details and edit
4. **Deleting Tasks**: Use the menu (three dots) to delete tasks

## Project Structure

```
lib/
├── data/
│   └── database.dart          # Data management
├── screens/
│   ├── add_task_screen.dart   # Add new task screen
│   └── task_detail_screen.dart # Task details screen
├── util/
│   └── task_card.dart         # Task display component
├── home_page.dart             # Main screen
└── main.dart                  # App entry point
```

## Dependencies

- `flutter`: Flutter framework
- `hive_flutter`: Local database storage
- `hive`: Database backend

## Contributing

Feel free to submit issues and enhancement requests!

## License

This project is open source and available under the [MIT License](LICENSE).