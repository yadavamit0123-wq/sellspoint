import 'package:cached_network_image/cached_network_image.dart';
import 'package:eClassify/app/routes.dart';
import 'package:eClassify/data/cubits/banner/sticky_strip_banner_cubit.dart';
import 'package:eClassify/data/model/banner/sticky_strip_banner.dart';
import 'package:eClassify/data/model/core/category.dart';
import 'package:eClassify/data/model/item/item_list.dart';
import 'package:eClassify/data/model/localized_string.dart';
import 'package:eClassify/utils/log.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

class StickyStripBannerBar extends StatefulWidget {
  const StickyStripBannerBar({super.key});

  static const double height = 56;

  @override
  State<StickyStripBannerBar> createState() => _StickyStripBannerBarState();
}

class _StickyStripBannerBarState extends State<StickyStripBannerBar> {
  bool _imageFailed = false;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StickyStripBannerCubit, StickyStripBannerState>(
      builder: (context, state) {
        if (state is! StickyStripBannerVisible || _imageFailed) {
          return const SizedBox.shrink();
        }

        final banner = state.banner;
        return Material(
          color: Theme.of(context).colorScheme.surface,
          child: SizedBox(
            width: double.infinity,
            height: StickyStripBannerBar.height,
            child: GestureDetector(
              onTap: () => _handleTap(context, banner),
              child: CachedNetworkImage(
                imageUrl: banner.image,
                fit: BoxFit.cover,
                width: double.infinity,
                height: StickyStripBannerBar.height,
                errorWidget: (_, _, _) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (!mounted || _imageFailed) return;
                    setState(() => _imageFailed = true);
                    context.read<StickyStripBannerCubit>().hide();
                  });
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _handleTap(BuildContext context, StickyStripBanner banner) async {
    switch (banner.adType) {
      case 'category':
        _openCategory(context, banner);
      case 'advertisement':
        _openAdvertisement(context, banner);
      case 'external_link':
        await _openExternalLink(banner.link);
      case 'only_banner':
      default:
        break;
    }
  }

  void _openCategory(BuildContext context, StickyStripBanner banner) {
    final category = banner.category;
    if (category != null) {
      Navigator.of(context).pushNamed(
        Routes.itemsList,
        arguments: CategoryMetaData(category: category),
      );
      return;
    }

    final categoryId = banner.categoryId;
    if (categoryId != null) {
      Navigator.of(context).pushNamed(
        Routes.itemsList,
        arguments: CategoryMetaData(
          category: Category(
            id: categoryId,
            name: LocalizedString(canonical: ''),
            image: '',
            isJobCategory: false,
            isPriceOptional: false,
            hasSubCategories: false,
          ),
        ),
      );
      return;
    }

    final slug = banner.categorySlug;
    if (slug != null) {
      Navigator.of(context).pushNamed(
        Routes.itemsList,
        arguments: CategorySlugMetaData(slug: slug),
      );
    }
  }

  void _openAdvertisement(BuildContext context, StickyStripBanner banner) {
    final slug = banner.advertisementSlug;
    if (slug != null) {
      Navigator.of(
        context,
      ).pushNamed(Routes.adDetailsScreen, arguments: {'slug': slug});
      return;
    }

    final itemId = banner.advertisementId;
    if (itemId != null) {
      Navigator.of(
        context,
      ).pushNamed(Routes.adDetailsScreen, arguments: {'item_id': itemId});
    }
  }

  Future<void> _openExternalLink(String? link) async {
    if (link == null) return;
    final uri = Uri.tryParse(link);
    if (uri == null) return;
    final didLaunch = await launchUrl(uri);
    if (!didLaunch) {
      Log.error('Could not launch the url', null, null);
    }
  }
}
