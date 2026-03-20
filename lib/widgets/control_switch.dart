import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ControlSwitch extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool isDestructive;

  const ControlSwitch({
    Key? key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.value,
    required this.onChanged,
    this.isDestructive = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: value ? (isDestructive ? AppTheme.dangerColor : AppTheme.primaryColor).withOpacity(0.5) : Colors.transparent,
          width: 1,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: value 
              ? (isDestructive ? AppTheme.dangerColor : AppTheme.primaryColor).withOpacity(0.2) 
              : Colors.white12,
          child: Icon(
            icon,
            color: value ? (isDestructive ? AppTheme.dangerColor : AppTheme.primaryColor) : Colors.white54,
          ),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        subtitle: Text(subtitle, style: const TextStyle(color: Colors.white60)),
        trailing: Switch(
          value: value,
          onChanged: onChanged,
          activeColor: isDestructive ? AppTheme.dangerColor : AppTheme.primaryColor,
        ),
      ),
    );
  }
}
