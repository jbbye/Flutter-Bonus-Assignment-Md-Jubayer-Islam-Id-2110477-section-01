import 'package:flutter/material.dart';

class TaskCardWidget extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData? icon;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final bool isLoading;

  const TaskCardWidget({
    super.key,
    required this.title,
    required this.subtitle,
    this.icon,
    this.onTap,
    this.onDelete,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    void _handleTap() {
      print("The card was tapped for $title: $subtitle");
    }

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        title: Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        subtitle: Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis),
        leading: icon != null ? Icon(icon) : const Icon(Icons.task),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: onTap ?? _handleTap,
              icon: const Icon(Icons.arrow_forward_ios),
              tooltip: "View task",
            ),
            if (onDelete != null)
              isLoading
                  ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                  : IconButton(
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete, color: Colors.red),
                    tooltip: "Delete task",
                  ),
          ],
        ),
      ),
    );
  }
}
