import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cave_x/core/theme/app_colors.dart';
import '../../domain/entities/saved_user_build_entity.dart';
import '../cubit/smart_builder_cubit.dart';
import '../cubit/smart_builder_state.dart';

class SavedBuildsSheet extends StatelessWidget {
  final ValueChanged<SavedUserBuildEntity> onSelectBuild;

  const SavedBuildsSheet({
    super.key,
    required this.onSelectBuild,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 24),
      decoration: const BoxDecoration(
        color: AppColors.surfaceBase,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.borderSubtle,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 14),
          const Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              'Saved Builds',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Flexible(
            child: BlocBuilder<SmartBuilderCubit, SmartBuilderState>(
              builder: (context, state) {
                if (state.isLoadingSavedBuilds) {
                  return const Padding(
                    padding: EdgeInsetsDirectional.all(32),
                    child: CircularProgressIndicator(
                      color: AppColors.primaryCyan,
                    ),
                  );
                }

                if (state.savedBuilds.isEmpty) {
                  return const Padding(
                    padding: EdgeInsetsDirectional.all(32),
                    child: Text(
                      'No saved builds yet. Save your current configuration to access it later.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  );
                }

                return ListView.separated(
                  shrinkWrap: true,
                  itemCount: state.savedBuilds.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final build = state.savedBuilds[index];
                    return Container(
                      padding: const EdgeInsetsDirectional.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceCard,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.borderSubtle),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () {
                                onSelectBuild(build);
                                Navigator.of(context).pop();
                              },
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    build.name,
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${build.items.length} parts • ${build.kind == 'my_pc' ? 'My Current PC' : 'Custom Desktop'}',
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Delete build',
                            onPressed: () => context
                                .read<SmartBuilderCubit>()
                                .deleteSavedBuild(build.id),
                            icon: const Icon(
                              Icons.delete_outline,
                              color: AppColors.stateError,
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
