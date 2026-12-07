import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/services/app_services.dart';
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
        phase: m['phase'] as String? ?? 'Discovery',
        progress: (m['progress'] as num?)?.toInt() ?? 0,
        leadName: m['lead_name'] as String?,
        updatedAt: DateTime.tryParse(m['updated_at']?.toString() ?? ''),
      );
}

class PortalMilestone {
  final String id;
  final String title;
  final String status;
  final DateTime? dueDate;

  const PortalMilestone({
    required this.id,
    required this.title,
    required this.status,
    this.dueDate,
  });

  factory PortalMilestone.fromMap(Map<String, dynamic> m) => PortalMilestone(
        id: m['id'].toString(),
        title: m['title'] as String? ?? '',
        status: m['status'] as String? ?? 'pending',
        dueDate: DateTime.tryParse(m['due_date']?.toString() ?? ''),
      );
}

class PortalTask {
  final String id;
  final String title;
  final String status;
  final String? assignee;
  final DateTime? dueDate;

  const PortalTask({
    required this.id,
    required this.title,
    required this.status,
    this.assignee,
    this.dueDate,
  });

  factory PortalTask.fromMap(Map<String, dynamic> m) => PortalTask(
        id: m['id'].toString(),
        title: m['title'] as String? ?? '',
        status: m['status'] as String? ?? 'todo',
        assignee: m['assignee'] as String?,
        dueDate: DateTime.tryParse(m['due_date']?.toString() ?? ''),
      );
}

class PortalBriefing {
  final String id;
  final String title;
  final String summary;
  final DateTime? publishedAt;

  const PortalBriefing({
    required this.id,
    required this.title,
    required this.summary,
    this.publishedAt,
  });

  factory PortalBriefing.fromMap(Map<String, dynamic> m) => PortalBriefing(
        id: m['id'].toString(),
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
        storagePath: m['storage_path'] as String? ?? '',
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
        amountUsd: (m['amount_usd'] as num?)?.toDouble() ?? 0,
        status: m['status'] as String? ?? 'open',
        paymentUrl: m['payment_url'] as String?,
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

  factory PortalSubscription.fromMap(Map<String, dynamic> m) => PortalSubscription(
        id: m['id'].toString(),
        planName: m['plan_name'] as String? ?? 'Engagement Plan',
        amountUsd: (m['amount_usd'] as num?)?.toDouble() ?? 0,
        interval: m['billing_interval'] as String? ?? 'month',
        status: m['status'] as String? ?? 'active',
        manageUrl: m['manage_url'] as String?,
        renewsAt: DateTime.tryParse(m['renews_at']?.toString() ?? ''),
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

  factory PortalNotification.fromMap(Map<String, dynamic> m) => PortalNotification(
        id: m['id'].toString(),
        title: m['title'] as String? ?? '',
        body: m['body'] as String? ?? '',
        category: m['category'] as String? ?? 'update',
        read: m['read'] as bool? ?? false,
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
        message: m['message'] as String? ?? '',
        createdAt: DateTime.tryParse(m['created_at']?.toString() ?? ''),
      );
}

class PortalRepository {
  SupabaseClient? get _client => AppServices.instance.supabase;

  Future<List<PortalProject>> fetchProjects() async {
    final c = _client;
    if (c == null || c.auth.currentUser == null) return [];
    final rows = await c
        .from('projects')
        .select()
        .order('updated_at', ascending: false);
    return (rows as List).map((e) => PortalProject.fromMap(e)).toList();
  }

  Future<List<PortalMilestone>> fetchMilestones(String projectId) async {
    final c = _client;
    if (c == null || c.auth.currentUser == null) return [];
    final rows = await c
        .from('project_milestones')
        .select()
        .eq('project_id', projectId)
        .order('due_date', ascending: true);
    return (rows as List).map((e) => PortalMilestone.fromMap(e)).toList();
  }

  Future<List<PortalTask>> fetchTasks(String projectId) async {
    final c = _client;
    if (c == null || c.auth.currentUser == null) return [];
    final rows = await c
        .from('project_tasks')
        .select()
        .eq('project_id', projectId)
        .order('due_date', ascending: true);
    return (rows as List).map((e) => PortalTask.fromMap(e)).toList();
  }

  Future<List<PortalBriefing>> fetchBriefings(String projectId) async {
    final c = _client;
    if (c == null || c.auth.currentUser == null) return [];
    final rows = await c
        .from('weekly_briefings')
        .select()
        .eq('project_id', projectId)
        .order('published_at', ascending: false);
    return (rows as List).map((e) => PortalBriefing.fromMap(e)).toList();
  }

  Future<List<PortalDocument>> fetchDocuments() async {
    final c = _client;
    if (c == null || c.auth.currentUser == null) return [];
    final rows = await c
        .from('documents')
        .select()
        .order('created_at', ascending: false);
    return (rows as List).map((e) => PortalDocument.fromMap(e)).toList();
  }

  /// Maximum upload size (25 MB) to protect devices with limited RAM.
  static const int maxUploadBytes = 25 * 1024 * 1024;

  /// Cross-platform (Web, Android, iOS) file upload using binary bytes.
  Future<void> uploadDocumentBytes(Uint8List bytes, String fileName) async {
    final c = _client;
    final uid = c?.auth.currentUser?.id;
    if (c == null || uid == null) {
      throw StateError('Please sign in to upload documents.');
    }
    if (bytes.lengthInBytes > maxUploadBytes) {
      throw StateError('File exceeds the 25 MB upload limit.');
    }
    final safeName = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final path = '$uid/${DateTime.now().millisecondsSinceEpoch}_$safeName';
    await c.storage.from('client-documents').uploadBinary(path, bytes);
    try {
      await c.from('documents').insert({
        'user_id': uid,
        'name': fileName,
        'storage_path': path,
        'size_bytes': bytes.lengthInBytes,
        'category': 'Client Upload',
      });
    } catch (_) {
      // Best-effort cleanup so failed DB inserts do not leave orphaned storage objects.
      try {
        await c.storage.from('client-documents').remove([path]);
      } catch (_) {}
      rethrow;
    }
  }

  Future<String> getDocumentDownloadUrl(String storagePath) async {
    final c = _client;
    if (c == null || c.auth.currentUser == null) {
      throw StateError('Please sign in to download documents.');
    }
    return c.storage.from('client-documents').createSignedUrl(storagePath, 300);
  }

  Future<List<PortalInvoice>> fetchInvoices() async {
    final c = _client;
    if (c == null || c.auth.currentUser == null) return [];
    final rows = await c
        .from('invoices')
        .select()
        .order('due_date', ascending: false);
    return (rows as List).map((e) => PortalInvoice.fromMap(e)).toList();
  }

  Future<List<PortalSubscription>> fetchSubscriptions() async {
    final c = _client;
    if (c == null || c.auth.currentUser == null) return [];
    final rows = await c
        .from('subscriptions')
        .select()
        .order('renews_at', ascending: true);
    return (rows as List).map((e) => PortalSubscription.fromMap(e)).toList();
  }

  Future<List<PortalNotification>> fetchNotifications() async {
    final c = _client;
    if (c == null || c.auth.currentUser == null) return [];
    final rows = await c
        .from('notifications')
        .select()
        .order('created_at', ascending: false);
    return (rows as List).map((e) => PortalNotification.fromMap(e)).toList();
  }

  Future<void> markNotificationRead(String id) async {
    final c = _client;
    if (c == null || c.auth.currentUser == null) return;
    await c.from('notifications').update({'read': true}).eq('id', id);
  }

  Future<List<PortalTicket>> fetchTickets() async {
    final c = _client;
    if (c == null || c.auth.currentUser == null) return [];
    final rows = await c
        .from('support_tickets')
        .select()
        .order('created_at', ascending: false);
    return (rows as List).map((e) => PortalTicket.fromMap(e)).toList();
  }

  Future<void> createTicket({
    required String subject,
    required String message,
    String priority = 'normal',
  }) async {
    final c = _client;
    final uid = c?.auth.currentUser?.id;
    if (c == null || uid == null) {
      throw StateError('Please sign in to open a support ticket.');
    }
    await c.from('support_tickets').insert({
      'user_id': uid,
      'subject': subject.trim(),
      'message': message.trim(),
      'priority': priority,
      'status': 'open',
    });
  }

  Future<void> updateUserProfile({
    required String firstName,
    required String lastName,
    required String companyName,
  }) async {
    final c = _client;
    final user = c?.auth.currentUser;
    if (c == null || user == null) {
      throw StateError('Please sign in to update your profile.');
    }
    await c.auth.updateUser(
      UserAttributes(
        data: {
          'first_name': firstName.trim(),
          'last_name': lastName.trim(),
          'company_name': companyName.trim(),
        },
      ),
    );
    await c.from('profiles').upsert({
      'id': user.id,
      'email': user.email,
      'first_name': firstName.trim(),
      'last_name': lastName.trim(),
      'company_name': companyName.trim(),
      'updated_at': DateTime.now().toIso8601String(),
    });
  }
}

final portalRepositoryProvider = Provider<PortalRepository>((ref) {
  return PortalRepository();
});

final portalProjectsProvider = FutureProvider<List<PortalProject>>((ref) {
  final userId = ref.watch(authProvider.select((s) => s.user?.id));
  if (userId == null) return Future.value(const []);
  return ref.read(portalRepositoryProvider).fetchProjects();
});

final portalDocumentsProvider = FutureProvider<List<PortalDocument>>((ref) {
  final userId = ref.watch(authProvider.select((s) => s.user?.id));
  if (userId == null) return Future.value(const []);
  return ref.read(portalRepositoryProvider).fetchDocuments();
});

final portalInvoicesProvider = FutureProvider<List<PortalInvoice>>((ref) {
  final userId = ref.watch(authProvider.select((s) => s.user?.id));
  if (userId == null) return Future.value(const []);
  return ref.read(portalRepositoryProvider).fetchInvoices();
});

final portalSubscriptionsProvider = FutureProvider<List<PortalSubscription>>((ref) {
  final userId = ref.watch(authProvider.select((s) => s.user?.id));
  if (userId == null) return Future.value(const []);
  return ref.read(portalRepositoryProvider).fetchSubscriptions();
});

final portalNotificationsProvider = FutureProvider<List<PortalNotification>>((ref) {
  final userId = ref.watch(authProvider.select((s) => s.user?.id));
  if (userId == null) return Future.value(const []);
  return ref.read(portalRepositoryProvider).fetchNotifications();
});

final portalTicketsProvider = FutureProvider<List<PortalTicket>>((ref) {
  final userId = ref.watch(authProvider.select((s) => s.user?.id));
  if (userId == null) return Future.value(const []);
  return ref.read(portalRepositoryProvider).fetchTickets();
});

final portalMilestonesProvider =
    FutureProvider.family<List<PortalMilestone>, String>((ref, projectId) {
  final userId = ref.watch(authProvider.select((s) => s.user?.id));
  if (userId == null) return Future.value(const []);
  return ref.read(portalRepositoryProvider).fetchMilestones(projectId);
});

final portalTasksProvider =
    FutureProvider.family<List<PortalTask>, String>((ref, projectId) {
  final userId = ref.watch(authProvider.select((s) => s.user?.id));
  if (userId == null) return Future.value(const []);
  return ref.read(portalRepositoryProvider).fetchTasks(projectId);
});

final portalBriefingsProvider =
    FutureProvider.family<List<PortalBriefing>, String>((ref, projectId) {
  final userId = ref.watch(authProvider.select((s) => s.user?.id));
  if (userId == null) return Future.value(const []);
  return ref.read(portalRepositoryProvider).fetchBriefings(projectId);
});
