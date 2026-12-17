import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/app_services.dart';
import '../../../core/services/syncognix_api_client.dart';
import '../../auth/providers/auth_provider.dart';

class PortalProject {
  final String id;
  final String name;
  final String status;
  final String phase;
  final int progress;
  final String? leadName;
  final DateTime? updatedAt;

  const PortalProject({
    required this.id,
    required this.name,
    required this.status,
    required this.phase,
    required this.progress,
    this.leadName,
    this.updatedAt,
  });

  factory PortalProject.fromMap(Map<String, dynamic> m) => PortalProject(
        id: m['id'].toString(),
        name: m['name'] as String? ?? 'Untitled Project',
        status: m['status'] as String? ?? 'active',
        phase: (m['phase'] ?? m['current_phase'] ?? 'Discovery').toString(),
        progress: (m['progress'] as num?)?.toInt() ?? 0,
        leadName: m['lead_name'] as String?,
        updatedAt: DateTime.tryParse(m['updated_at']?.toString() ?? ''),
      );
}

class PortalMilestone {
  final String id;
  final String projectId;
  final String title;
  final String status;
  final DateTime? dueDate;

  const PortalMilestone({
    required this.id,
    this.projectId = '',
    required this.title,
    required this.status,
    this.dueDate,
  });

  factory PortalMilestone.fromMap(Map<String, dynamic> m) => PortalMilestone(
        id: m['id'].toString(),
        projectId: m['project_id']?.toString() ?? '',
        title: m['title'] as String? ?? '',
        status: m['status'] as String? ?? 'pending',
        dueDate: DateTime.tryParse(m['due_date']?.toString() ?? ''),
      );
}

class PortalTask {
  final String id;
  final String projectId;
  final String title;
  final String status;
  final String? assignee;
  final DateTime? dueDate;

  const PortalTask({
    required this.id,
    this.projectId = '',
    required this.title,
    required this.status,
    this.assignee,
    this.dueDate,
  });

  factory PortalTask.fromMap(Map<String, dynamic> m) => PortalTask(
        id: m['id'].toString(),
        projectId: m['project_id']?.toString() ?? '',
        title: m['title'] as String? ?? '',
        status: m['status'] as String? ?? 'todo',
        assignee: m['assignee'] as String?,
        dueDate: DateTime.tryParse(m['due_date']?.toString() ?? ''),
      );
}

class PortalBriefing {
  final String id;
  final String projectId;
  final String title;
  final String summary;
  final DateTime? publishedAt;

  const PortalBriefing({
    required this.id,
    this.projectId = '',
    required this.title,
    required this.summary,
    this.publishedAt,
  });

  factory PortalBriefing.fromMap(Map<String, dynamic> m) => PortalBriefing(
        id: m['id'].toString(),
        projectId: m['project_id']?.toString() ?? '',
        title: m['title'] as String? ?? 'Weekly Briefing',
        summary: m['summary'] as String? ?? '',
        publishedAt: DateTime.tryParse(m['published_at']?.toString() ?? ''),
      );
}

class PortalDocument {
  final String id;
  final String name;
  final String storagePath;
  final String? category;
  final DateTime? createdAt;

  const PortalDocument({
    required this.id,
    required this.name,
    required this.storagePath,
    this.category,
    this.createdAt,
  });

  factory PortalDocument.fromMap(Map<String, dynamic> m) => PortalDocument(
        id: m['id'].toString(),
        name: m['name'] as String? ?? 'Document',
        storagePath: (m['storage_path'] ?? m['id'] ?? '').toString(),
        category: m['category'] as String?,
        createdAt: DateTime.tryParse(m['created_at']?.toString() ?? ''),
      );
}

class PortalInvoice {
  final String id;
  final String invoiceNumber;
  final double amountUsd;
  final String status;
  final String? paymentUrl;
  final DateTime? dueDate;

  const PortalInvoice({
    required this.id,
    required this.invoiceNumber,
    required this.amountUsd,
    required this.status,
    this.paymentUrl,
    this.dueDate,
  });

  factory PortalInvoice.fromMap(Map<String, dynamic> m) => PortalInvoice(
        id: m['id'].toString(),
        invoiceNumber: m['invoice_number'] as String? ?? m['id'].toString(),
        amountUsd:
            ((m['amount_usd'] ?? m['amount_due']) as num?)?.toDouble() ?? 0,
        status: m['status'] as String? ?? 'open',
        paymentUrl: (m['payment_url'] ?? m['hosted_invoice_url']) as String?,
        dueDate: DateTime.tryParse(m['due_date']?.toString() ?? ''),
      );
}

class PortalSubscription {
  final String id;
  final String planName;
  final double amountUsd;
  final String interval;
  final String status;
  final String? manageUrl;
  final DateTime? renewsAt;

  const PortalSubscription({
    required this.id,
    required this.planName,
    required this.amountUsd,
    required this.interval,
    required this.status,
    this.manageUrl,
    this.renewsAt,
  });

  factory PortalSubscription.fromMap(Map<String, dynamic> m) =>
      PortalSubscription(
        id: m['id'].toString(),
        planName: (m['plan_name'] ?? m['service_name'] ?? 'Engagement Plan')
            .toString(),
        amountUsd: ((m['amount_usd'] ?? m['amount']) as num?)?.toDouble() ?? 0,
        interval:
            (m['billing_interval'] ?? m['billing_cycle'] ?? 'month').toString(),
        status: m['status'] as String? ?? 'active',
        manageUrl: m['manage_url'] as String?,
        renewsAt: DateTime.tryParse(
          (m['renews_at'] ?? m['renewal_date'])?.toString() ?? '',
        ),
      );
}

class PortalNotification {
  final String id;
  final String title;
  final String body;
  final String category;
  final bool read;
  final DateTime? createdAt;

  const PortalNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.read,
    this.createdAt,
  });

  factory PortalNotification.fromMap(Map<String, dynamic> m) =>
      PortalNotification(
        id: m['id'].toString(),
        title: m['title'] as String? ?? '',
        body: (m['body'] ?? m['message'] ?? '').toString(),
        category: (m['category'] ?? m['type'] ?? 'update').toString(),
        read: m['read'] == true || m['read_at'] != null,
        createdAt: DateTime.tryParse(m['created_at']?.toString() ?? ''),
      );
}

class PortalTicket {
  final String id;
  final String subject;
  final String status;
  final String priority;
  final String message;
  final DateTime? createdAt;

  const PortalTicket({
    required this.id,
    required this.subject,
    required this.status,
    required this.priority,
    required this.message,
    this.createdAt,
  });

  factory PortalTicket.fromMap(Map<String, dynamic> m) => PortalTicket(
        id: m['id'].toString(),
        subject: m['subject'] as String? ?? '',
        status: m['status'] as String? ?? 'open',
        priority: m['priority'] as String? ?? 'normal',
        message: (m['message'] ?? m['description'] ?? '').toString(),
        createdAt: DateTime.tryParse(m['created_at']?.toString() ?? ''),
      );
}

class PortalSnapshot {
  final List<PortalProject> projects;
  final List<PortalMilestone> milestones;
  final List<PortalTask> tasks;
  final List<PortalBriefing> briefings;
  final List<PortalDocument> documents;
  final List<PortalInvoice> invoices;
  final List<PortalSubscription> subscriptions;
  final List<PortalNotification> notifications;
  final List<PortalTicket> tickets;

  const PortalSnapshot({
    this.projects = const [],
    this.milestones = const [],
    this.tasks = const [],
    this.briefings = const [],
    this.documents = const [],
    this.invoices = const [],
    this.subscriptions = const [],
    this.notifications = const [],
    this.tickets = const [],
  });

  factory PortalSnapshot.fromMap(Map<String, dynamic> data) {
    List<T> parseList<T>(String key, T Function(Map<String, dynamic>) fn) {
      final raw = data[key];
      if (raw is! List) return const [];
      return raw
          .whereType<Map>()
          .map((e) => fn(Map<String, dynamic>.from(e)))
          .toList();
    }

    return PortalSnapshot(
      projects: parseList('projects', PortalProject.fromMap),
      milestones: parseList('milestones', PortalMilestone.fromMap),
      tasks: parseList('tasks', PortalTask.fromMap),
      briefings: parseList('briefings', PortalBriefing.fromMap),
      documents: parseList('documents', PortalDocument.fromMap),
      invoices: parseList('invoices', PortalInvoice.fromMap),
      subscriptions: parseList('subscriptions', PortalSubscription.fromMap),
      notifications: parseList('notifications', PortalNotification.fromMap),
      tickets: parseList('tickets', PortalTicket.fromMap),
    );
  }
}

class PortalRepository {
  SyncognixApiClient get _api => AppServices.instance.api;

  /// Maximum upload size (25 MB) matching Hostinger MySQL `document_files` limit.
  static const int maxUploadBytes = 25 * 1024 * 1024;

  Future<PortalSnapshot> fetchSnapshot() async {
    if (!_api.isAuthenticated) return const PortalSnapshot();
    final data = await _api.getJson('/portal');
    return PortalSnapshot.fromMap(data);
  }

  /// Cross-platform (Web, Android, iOS) file upload to Hostinger MySQL (`document_files`).
  Future<void> uploadDocument(
      Stream<List<int>> stream, int length, String fileName) async {
    if (!_api.isAuthenticated) {
      throw StateError('Please sign in to upload documents.');
    }
    if (length <= 0 || length > maxUploadBytes) {
      throw StateError('File exceeds the 25 MB upload limit.');
    }
    // Some providers report the wrong file size. Never send past the limit.
    Stream<List<int>> checked() async* {
      var received = 0;
      await for (final chunk in stream) {
        received += chunk.length;
        if (received > length) {
          throw StateError('The file changed while uploading.');
        }
        yield chunk;
      }
      if (received != length) {
        throw StateError('The file could not be read completely.');
      }
    }

    await _api.uploadMultipart(
      '/documents',
      stream: checked(),
      length: length,
      filename: fileName,
    );
  }

  /// Requests a short-lived HMAC-signed download URL from Hostinger MySQL API.
  Future<String> getDocumentDownloadUrl(String documentId) async {
    if (!_api.isAuthenticated) {
      throw StateError('Please sign in to download documents.');
    }
    final res = await _api
        .postJson('/documents/${Uri.encodeComponent(documentId)}', const {});
    final url = res['url']?.toString() ?? '';
    if (url.isEmpty) {
      throw StateError('Download link could not be generated.');
    }
    return url;
  }

  Future<void> markNotificationRead(String id) async {
    if (!_api.isAuthenticated) return;
    await _api.postJson('/notifications/$id/read', const {});
  }

  Future<void> createTicket({
    required String subject,
    required String message,
    String priority = 'normal',
  }) async {
    if (!_api.isAuthenticated) {
      throw StateError('Please sign in to open a support ticket.');
    }
    await _api.postJson('/tickets', {
      'subject': subject.trim(),
      'message': message.trim(),
      'priority': priority,
    });
  }

  Future<SyncognixUser?> updateUserProfile({
    required String firstName,
    required String lastName,
    required String companyName,
  }) async {
    if (!_api.isAuthenticated) {
      throw StateError('Please sign in to update your profile.');
    }
    final res = await _api.patchJson('/profile', {
      'first_name': firstName.trim(),
      'last_name': lastName.trim(),
      'company_name': companyName.trim(),
    });
    final userMap = res['user'] as Map<String, dynamic>?;
    if (userMap != null) {
      final updated = SyncognixUser.fromMap(userMap);
      await _api.updateCachedUser(updated);
      return updated;
    }
    return null;
  }
}

final portalRepositoryProvider = Provider<PortalRepository>((ref) {
  return PortalRepository();
});

final portalSnapshotProvider = FutureProvider<PortalSnapshot>((ref) {
  final userId = ref.watch(authProvider.select((s) => s.user?.id));
  if (userId == null) return Future.value(const PortalSnapshot());
  return ref.read(portalRepositoryProvider).fetchSnapshot();
});

final portalProjectsProvider = FutureProvider<List<PortalProject>>((ref) async {
  final snap = await ref.watch(portalSnapshotProvider.future);
  return snap.projects;
});

final portalDocumentsProvider =
    FutureProvider<List<PortalDocument>>((ref) async {
  final snap = await ref.watch(portalSnapshotProvider.future);
  return snap.documents;
});

final portalInvoicesProvider = FutureProvider<List<PortalInvoice>>((ref) async {
  final snap = await ref.watch(portalSnapshotProvider.future);
  return snap.invoices;
});

final portalSubscriptionsProvider =
    FutureProvider<List<PortalSubscription>>((ref) async {
  final snap = await ref.watch(portalSnapshotProvider.future);
  return snap.subscriptions;
});

final portalNotificationsProvider =
    FutureProvider<List<PortalNotification>>((ref) async {
  final snap = await ref.watch(portalSnapshotProvider.future);
  return snap.notifications;
});

final portalTicketsProvider = FutureProvider<List<PortalTicket>>((ref) async {
  final snap = await ref.watch(portalSnapshotProvider.future);
  return snap.tickets;
});

final portalMilestonesProvider =
    FutureProvider.family<List<PortalMilestone>, String>(
        (ref, projectId) async {
  final snap = await ref.watch(portalSnapshotProvider.future);
  return snap.milestones
      .where((m) => m.projectId.isEmpty || m.projectId == projectId)
      .toList();
});

final portalTasksProvider =
    FutureProvider.family<List<PortalTask>, String>((ref, projectId) async {
  final snap = await ref.watch(portalSnapshotProvider.future);
  return snap.tasks
      .where((t) => t.projectId.isEmpty || t.projectId == projectId)
      .toList();
});

final portalBriefingsProvider =
    FutureProvider.family<List<PortalBriefing>, String>((ref, projectId) async {
  final snap = await ref.watch(portalSnapshotProvider.future);
  return snap.briefings
      .where((b) => b.projectId.isEmpty || b.projectId == projectId)
      .toList();
});
