enum AlertSeverity { info, warning, critical }

class SystemAlert {
  final String id;
  final String title;
  final String message;
  final AlertSeverity severity;
  final DateTime timestamp;
  final bool isResolved;

  SystemAlert({
    required this.id,
    required this.title,
    required this.message,
    required this.severity,
    required this.timestamp,
    this.isResolved = false,
  });

  factory SystemAlert.fromJson(Map<String, dynamic> json) {
    AlertSeverity parsedSeverity = AlertSeverity.info;
    if (json['severity'] == 'warning') parsedSeverity = AlertSeverity.warning;
    if (json['severity'] == 'critical') parsedSeverity = AlertSeverity.critical;

    return SystemAlert(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      severity: parsedSeverity,
      timestamp: json['timestamp'] != null 
          ? DateTime.parse(json['timestamp']) 
          : DateTime.now(),
      isResolved: json['isResolved'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'severity': severity.toString().split('.').last,
      'timestamp': timestamp.toIso8601String(),
      'isResolved': isResolved,
    };
  }
}
