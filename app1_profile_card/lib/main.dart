import 'package:flutter/material.dart';

void main() => runApp(const StudentApp());

class StudentApp extends StatefulWidget {
  const StudentApp({super.key});

  @override
  State<StudentApp> createState() => _StudentAppState();
}

class _StudentAppState extends State<StudentApp> {
  bool _dark = false;

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Student ID',
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: const Color(0xff5066d8),
          brightness: _dark ? Brightness.dark : Brightness.light,
        ),
        home: ProfileScreen(
          dark: _dark,
          onThemeChanged: (value) => setState(() => _dark = value),
        ),
      );
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    required this.dark,
    required this.onThemeChanged,
    super.key,
  });

  final bool dark;
  final ValueChanged<bool> onThemeChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final width = MediaQuery.sizeOf(context).width;
    return Scaffold(
      appBar: AppBar(
        title: const Text('My student ID'),
        actions: [
          const Icon(Icons.light_mode_outlined, size: 20),
          Switch(
            value: dark,
            onChanged: onThemeChanged,
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(width < 360 ? 16 : 24),
            child: Column(
              children: [
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 48,
                          backgroundColor: theme.colorScheme.primaryContainer,
                          child: Text(
                            'GI',
                            style: theme.textTheme.headlineMedium?.copyWith(
                              color: theme.colorScheme.onPrimaryContainer,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Goodluck Ihimoyan',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'COMPUTER SCIENCE  ·  300 LEVEL',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Chip(
                          avatar: const Icon(Icons.badge_outlined, size: 18),
                          label: const Text('24/10MSC029'),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Curious computer science student who enjoys building '
                          'useful software and learning something new every day.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Column(
                    children: const [
                      ListTile(
                        leading: Icon(Icons.email_outlined),
                        title: Text('Email'),
                        subtitle: Text('ihimoyang@gmail.com'),
                      ),
                      Divider(height: 1, indent: 72),
                      ListTile(
                        leading: Icon(Icons.phone_outlined),
                        title: Text('Phone'),
                        subtitle: Text('Add your phone number'),
                      ),
                      Divider(height: 1, indent: 72),
                      ListTile(
                        leading: Icon(Icons.code),
                        title: Text('GitHub'),
                        subtitle: Text('GSHOCKdev'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
