import 'package:eClassify/data/cubits/item/create_featured_ad_cubit.dart';
import 'package:eClassify/data/cubits/item/fetch_item_cubit.dart';
import 'package:eClassify/data/cubits/subscription/fetch_user_package_limit_cubit.dart';
import 'package:eClassify/data/model/item/publish_spot.dart';
import 'package:eClassify/data/model/subscription/subscription_package.dart';
import 'package:eClassify/data/repositories/publish_spot_repository.dart';
import 'package:eClassify/utils/constant.dart';
import 'package:eClassify/ui/screens/widgets/custom_image.dart';
import 'package:eClassify/ui/theme/theme_colors.dart';
import 'package:eClassify/ui/theme/theme_extensions.dart';
import 'package:eClassify/utils/app_assets.dart';
import 'package:eClassify/utils/color_mappers/primary_color_mapper.dart';
import 'package:eClassify/utils/dialogs/no_package_available_dialog.dart';
import 'package:eClassify/utils/extensions/extensions.dart';
import 'package:eClassify/utils/helper_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class FeatureAdCard extends StatelessWidget {
  const FeatureAdCard({required this.itemId, this.status, super.key});

  final int itemId;
  final String? status;

  Future<bool?> _showConfirmationDialog(BuildContext context) async {
    return showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            'createFeaturedAd'.translate(context),
            style: context.titleMedium,
            textAlign: TextAlign.center,
          ),
          content: Text(
            'areYouSureToCreateThisItemAsAFeaturedAd'.translate(context),
            textAlign: TextAlign.center,
            style: context.bodyMedium,
          ),
          actions: [
            Row(
              spacing: 10,
              children: [
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: context.colorScheme.surface,
                      foregroundColor: context.colorScheme.onSurface,
                    ),
                    onPressed: () => Navigator.of(context).pop(false),
                    child: Text('cancel'.translate(context)),
                  ),
                ),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    child: Text('yes'.translate(context)),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Future<List<String>?> _selectPublishSpots(BuildContext context) async {
    final spots = await PublishSpotRepository.instance.fetch();
    if (!context.mounted) return const [];
    if (spots.isEmpty) return const [];

    return showModalBottomSheet<List<String>>(
      context: context,
      showDragHandle: true,
      builder: (context) => _PublishSpotSheet(spots: spots),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<CreateFeaturedAdCubit, CreateFeaturedAdState>(
          listener: (context, state) {
            if (state is CreateFeaturedAdInSuccess) {
              HelperUtils.showSnackBarMessage(
                context,
                state.responseMessage.toString(),
                messageDuration: 3,
              );
              context.read<FetchItemCubit>().fetchItem(itemId: itemId);
            }
            if (state is CreateFeaturedAdFailure) {
              HelperUtils.showSnackBarMessage(
                context,
                state.error.toString(),
                messageDuration: 3,
              );
            }
          },
        ),
        BlocListener<FetchUserPackageLimitCubit, FetchUserPackageLimitState>(
          listener: (context, state) async {
            if (state is FetchUserPackageLimitFailure) {
              NoPackageAvailableDialog.show(
                context,
                type: SubscriptionPackageType.featuredAds,
              );
            }
            if (state is FetchUserPackageLimitInSuccess) {
              final shouldFeature =
                  await _showConfirmationDialog(context) ?? false;
              if (!shouldFeature || !context.mounted) return;

              List<String>? positions;
              if (status == Constant.statusApproved) {
                positions = await _selectPublishSpots(context);
                if (!context.mounted) return;
                if (positions == null) return;
              }

              context.read<CreateFeaturedAdCubit>().createFeaturedAds(
                itemId: itemId,
                positions: positions?.isEmpty ?? true ? null : positions,
              );
            }
          },
        ),
      ],
      child: Card.filled(
        color: context.colorScheme.primary.withValues(alpha: .1),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            spacing: 16,
            children: [
              CustomImage(
                src: AppAssets.illustrators.createAdd,
                size: Size(64, 76),
                svgColorMapper: PrimaryColorMapper(context.colorScheme.primary),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 16,
                  children: [
                    Text(
                      'featureAdDescription'.translate(context),
                      style: context.titleMedium,
                    ),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: Size.fromHeight(40),
                      ),
                      onPressed: () {
                        context
                            .read<FetchUserPackageLimitCubit>()
                            .fetchUserPackageLimit(
                              packageType: SubscriptionPackageType.featuredAds,
                            );
                      },
                      child: Text('createFeaturedAd'.translate(context)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PublishSpotSheet extends StatefulWidget {
  const _PublishSpotSheet({required this.spots});

  final List<PublishSpot> spots;

  @override
  State<_PublishSpotSheet> createState() => _PublishSpotSheetState();
}

class _PublishSpotSheetState extends State<_PublishSpotSheet> {
  final Set<String> _selected = {};

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'selectPublishSpots'.translate(context),
              style: context.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            for (final spot in widget.spots)
              CheckboxListTile(
                value: _selected.contains(spot.key),
                title: Text(spot.name.isEmpty ? spot.key : spot.name),
                onChanged: (checked) {
                  setState(() {
                    if (checked ?? false) {
                      _selected.add(spot.key);
                    } else {
                      _selected.remove(spot.key);
                    }
                  });
                },
              ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(<String>[]),
              child: Text('useDefaultFeatured'.translate(context)),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: _selected.isEmpty
                  ? null
                  : () => Navigator.of(context).pop(_selected.toList()),
              child: Text('featureOnSelectedSpots'.translate(context)),
            ),
          ],
        ),
      ),
    );
  }
}
