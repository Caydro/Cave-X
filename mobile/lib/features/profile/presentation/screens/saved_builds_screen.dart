import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/cyber_snackbar.dart';

class SavedBuildsScreen extends StatefulWidget {
  const SavedBuildsScreen({super.key});

  @override
  State<SavedBuildsScreen> createState() => _SavedBuildsScreenState();
}

class _SavedBuildsScreenState extends State<SavedBuildsScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  List<Map<String, dynamic>> _builds = [];

  @override
  void initState() {
    super.initState();
    _fetchSavedBuilds();
  }

  Future<void> _fetchSavedBuilds() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final client = sl<ApiClient>();
      final response = await client.get<Map<String, dynamic>>('/builder/saved');
      final data = response.data?['data'] as Map<String, dynamic>?;
      final list = (data?['data'] as List<dynamic>?) ?? [];
      setState(() {
        _builds = list.map((e) => e as Map<String, dynamic>).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  void _copyShareCode(String code) {
    Clipboard.setData(ClipboardData(text: code));
    CyberSnackBar.showSuccess(
      context: context,
      title: 'Code Copied',
      subtitle: 'Rig share code $code copied to clipboard.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Rig Builds'),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primaryCyan));
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: AppColors.stateError),
              const SizedBox(height: 12),
              Text(_errorMessage!, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textPrimary)),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _fetchSavedBuilds,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryCyan,
                  minimumSize: const Size(120, 40),
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_builds.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.surfaceCard,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.borderSubtle),
                ),
                child: const Icon(Icons.memory, size: 40, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 20),
              const Text(
                'No Saved Rig Builds',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 8),
              const Text(
                'Customize and test GPU, CPU, and motherboard hardware compatibility in the PC Builder engine.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.4),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () => context.go('/builder'),
                icon: const Icon(Icons.tune, size: 18),
                label: const Text('Open PC Builder Engine'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryCyan,
                  foregroundColor: const Color(0xFF001F24),
                  minimumSize: const Size(220, 48),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.primaryCyan,
      backgroundColor: AppColors.surfaceCard,
      onRefresh: _fetchSavedBuilds,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _builds.length,
        itemBuilder: (context, index) {
          final rig = _builds[index];
          final title = rig['title'] as String? ?? 'Custom Cave X Rig';
          final shareCode = rig['share_code'] as String? ?? '';
          final items = (rig['items'] as List<dynamic>?) ?? [];
          final totalCostPiastres = (rig['total_price_piastres'] as int?) ?? 0;
          final totalCostEgp = totalCostPiastres / 100.0;

          return Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    if (shareCode.isNotEmpty)
                      GestureDetector(
                        onTap: () => _copyShareCode(shareCode),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: AppColors.primaryCyan.withAlpha(60)),
                          ),
                          child: Row(
                            children: [
                              Text(
                                shareCode,
                                style: const TextStyle(
                                  color: AppColors.primaryCyan,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 11,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(Icons.copy, size: 12, color: AppColors.primaryCyan),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${items.length} Configured Components • Estimated Total: EGP ${totalCostEgp.toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 14),
                const Divider(color: AppColors.borderSubtle),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => _copyShareCode(shareCode),
                      icon: const Icon(Icons.share, size: 14),
                      label: const Text('Share Code', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        side: const BorderSide(color: AppColors.borderSubtle),
                        minimumSize: const Size(0, 32),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => context.go('/builder'),
                      icon: const Icon(Icons.tune, size: 14),
                      label: const Text('Open in Builder', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryCyan,
                        foregroundColor: const Color(0xFF001F24),
                        minimumSize: const Size(0, 32),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
