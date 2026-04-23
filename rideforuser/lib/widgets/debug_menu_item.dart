import 'package:flutter/material.dart';

class DebugMenuItem extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  final bool showInRelease;

  const DebugMenuItem({
    Key? key,
    required this.title,
    required this.icon,
    required this.onTap,
    this.showInRelease = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // In release mode, only show if explicitly allowed
    const bool isReleaseMode = bool.fromEnvironment('dart.vm.product');
    if (isReleaseMode && !showInRelease) {
      return const SizedBox.shrink();
    }

    return ListTile(
      leading: Icon(
        icon,
        color: Colors.orange,
      ),
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.orange,
          fontWeight: FontWeight.bold,
        ),
      ),
      trailing: const Icon(
        Icons.arrow_forward_ios,
        size: 16,
        color: Colors.orange,
      ),
      onTap: onTap,
    );
  }
}

class DebugMenuSection extends StatelessWidget {
  final List<Widget> children;
  final String title;

  const DebugMenuSection({
    Key? key,
    required this.children,
    required this.title,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // In release mode, hide the entire debug section
    const bool isReleaseMode = bool.fromEnvironment('dart.vm.product');
    if (isReleaseMode) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.orange,
            ),
          ),
        ),
        Card(
          margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
          elevation: 2,
          child: Column(
            children: children,
          ),
        ),
      ],
    );
  }
}
