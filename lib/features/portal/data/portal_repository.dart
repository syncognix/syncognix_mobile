import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/services/app_services.dart';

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

  Future<void> uploadDocument(File file, String fileName) async {
    final c = _client;
    final uid = c?.auth.currentUser?.id;
    if (c == null || uid == null) {
      throw StateError('Sign in with Supabase configured to upload documents.');
    }
    final path = '$uid/${DateTime.now().millisecondsSinceEpoch}_$fileName';
    await c.storage.from('client-documents').upload(path, file);
    await c.from('documents').insert({
      'user_id': uid,
      'name': fileName,
      'storage_path': path,
      'category': 'Client Upload',
    });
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
      throw StateError('Sign in with Supabase configured to open a support ticket.');
    }
    await c.from('support_tickets').insert({
      'user_id': uid,
      'subject': subject.trim(),
      'message': message.trim(),
      'priority': priority,
      'status': 'open',
    });
  }
}

final portalRepositoryProvider = Provider<PortalRepository>((ref) {
  return PortalRepository();
});

final portalProjectsProvider = FutureProvider<List<PortalProject>>((ref) {
  return ref.read(portalRepositoryProvider).fetchProjects();
});

final portalDocumentsProvider = FutureProvider<List<PortalDocument>>((ref) {
  return ref.read(portalRepositoryProvider).fetchDocuments();
});

final portalInvoicesProvider = FutureProvider<List<PortalInvoice>>((ref) {
  return ref.read(portalRepositoryProvider).fetchInvoices();
});

final portalTicketsProvider = FutureProvider<List<PortalTicket>>((ref) {
  return ref.read(portalRepositoryProvider).fetchTickets();
});
