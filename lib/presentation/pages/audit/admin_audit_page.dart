import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/audit/audit_bloc.dart';
import '../../blocs/audit/audit_event.dart';
import '../../blocs/audit/audit_state.dart';class AdminAuditLogPage extends StatefulWidget {
  const AdminAuditLogPage({super.key});  @override
  State<AdminAuditLogPage> createState() => _AdminAuditLogPageState();
}class _AdminAuditLogPageState extends State<AdminAuditLogPage> {
  @override
  void initState() {
    super.initState();
    context.read<AuditBloc>().add(LoadLogs());
  }  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Audit Log (System Integrity)"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<AuditBloc>().add(RefreshLogs()),
          ),
        ],
      ),
      body: BlocBuilder<AuditBloc, AuditState>(
        builder: (context, state) {
          if (state is AuditLoading || state is AuditInitial) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is AuditError) {
            return Center(child: Text("Gagal memuat log: \${state.message}"));
          } else if (state is AuditLoaded) {
            final logs = state.logs;
            if (logs.isEmpty) {
              return const Center(
                child: Text("Belum ada jejak catatan audit."),
              );
            }
            return ListView.separated(
              itemCount: logs.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final log = logs[index];
                return ListTile(
                  leading: const Icon(Icons.security, color: Colors.blueGrey),
                  title: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "[ \${log['action_type']} : \${log['entity_type'].toString().toUpperCase()} ]",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        log['timestamp'] != null
                            ? DateTime.parse(
                                log['timestamp'],
                              ).toLocal().toString().split('.')[0]
                            : '-',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Actor: \${log['profiles'] != null ? log['profiles']['email'] : log['user_id']} (\${log['user_role']})",
                      ),
                      if (log['entity_id'] != null &&
                          log['entity_id'].toString().isNotEmpty)
                        Text("Target ID: \${log['entity_id']}"),
                      if (log['metadata'] != null)
                        Text(
                          "Mtdt: \${log['metadata'].toString()}",
                          style: const TextStyle(color: Colors.brown),
                        ),
                    ],
                  ),
                  isThreeLine: true,
                );
              },
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
