// ignore_for_file: invalid_use_of_protected_member

import 'dart:async';

import 'package:eClassify/app/routes.dart';
import 'package:eClassify/data/cubits/app_update_cubit.dart';
import 'package:eClassify/data/cubits/system/bottom_nav_cubit.dart';
import 'package:eClassify/ui/listeners/notification_provider.dart';
import 'package:eClassify/ui/screens/chat/inbox/chat_list_screen.dart';
import 'package:eClassify/ui/screens/home/home_screen.dart';
import 'package:eClassify/ui/screens/item/my_items_screen.dart';
import 'package:eClassify/ui/screens/item/video_ads_screen/video_ads_screen.dart';
import 'package:eClassify/ui/screens/profile_tab_screen/profile_tab_screen.dart';
import 'package:eClassify/data/cubits/banner/sticky_strip_banner_cubit.dart';
import 'package:eClassify/ui/screens/widgets/bottom_navigation_bar/app_fab.dart';
import 'package:eClassify/ui/screens/widgets/bottom_navigation_bar/custom_bottom_navigation_bar.dart';
import 'package:eClassify/ui/screens/widgets/sticky_strip_banner_bar.dart';
import 'package:eClassify/ui/screens/widgets/dialogs/app_review_dialog.dart';
import 'package:eClassify/ui/screens/widgets/version_update_dialog.dart';
import 'package:eClassify/utils/app_review_prompt.dart';
import 'package:eClassify/utils/constant.dart';
import 'package:eClassify/utils/extensions/extensions.dart';
import 'package:eClassify/utils/helper_utils.dart';
import 'package:eClassify/utils/seller_slug_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MainActivity extends StatefulWidget {
  final String from;
  final String? itemSlug;
  final String? sellerId;

  MainActivity({Key? key, required this.from, this.itemSlug, this.sellerId})
    : super(key: key);

  @override
  State<MainActivity> createState() => MainActivityState();

  static Route route(RouteSettings routeSettings) {
    Map arguments = routeSettings.arguments as Map;
    return MaterialPageRoute(
      builder: (_) => NotificationProvider(
        child: BlocProvider(
          create: (context) => AppUpdateCubit(),
          child: MainActivity(
            from: arguments['from'] as String,
            itemSlug: arguments['slug'] as String?,
            sellerId: arguments['sellerId'] as String?,
          ),
        ),
      ),
    );
  }
}

class MainActivityState extends State<MainActivity> {
  final PageController _pageController = PageController();

  Timer? _timer;
  bool _reviewDialogOpen = false;
  bool _bottomNavVisible = true;

  @override
  void initState() {
    super.initState();

    ///This will check for update
    versionCheck();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<StickyStripBannerCubit>().fetch();
    });

    if (widget.itemSlug != null) {
      Navigator.of(context).pushNamed(
        Routes.adDetailsScreen,
        arguments: {"slug": widget.itemSlug!},
      );
    }
    if (widget.sellerId != null) {
      final parsedId = SellerSlugHelper.parseSellerId(widget.sellerId!);
      if (parsedId != null) {
        Navigator.pushNamed(
          context,
          Routes.sellerProfileScreen,
          arguments: parsedId,
        );
      }
    }
  }

  Future<void> _handleBack() async {
    if (_reviewDialogOpen) return;

    if (context.read<BottomNavCubit>().state != BottomTab.home) {
      context.read<BottomNavCubit>().changeTab(BottomTab.home);
      return;
    }

    if (_timer == null) {
      _timer = Timer(const Duration(seconds: 2), () {
        _timer?.cancel();
        _timer = null;
      });
      HelperUtils.showSnackBarMessage(
        context,
        "pressAgainToExit".translate(context),
        isFloating: true,
      );
      return;
    }

    _timer?.cancel();
    _timer = null;

    if (!AppReviewPrompt.shouldShow()) {
      SystemNavigator.pop();
      return;
    }

    _reviewDialogOpen = true;
    await AppReviewPrompt.markPrompted();
    if (!mounted) {
      _reviewDialogOpen = false;
      return;
    }

    final action = await AppReviewDialog.show(context);
    _reviewDialogOpen = false;
    if (!mounted) return;

    if (action == AppReviewAction.rate) {
      await AppReviewPrompt.markRated();
      await AppReviewPrompt.openStoreListing();
      return;
    }

    if (action == AppReviewAction.exit) {
      SystemNavigator.pop();
    }
  }

  void _setBottomNavVisible(bool visible) {
    if (_bottomNavVisible == visible) return;
    setState(() => _bottomNavVisible = visible);
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) return false;

    if (notification.metrics.pixels <= 0) {
      _setBottomNavVisible(true);
      return false;
    }

    if (notification is UserScrollNotification) {
      if (notification.direction == ScrollDirection.reverse) {
        _setBottomNavVisible(false);
      } else if (notification.direction == ScrollDirection.forward) {
        _setBottomNavVisible(true);
      }
    }
    return false;
  }

  void versionCheck() async {
    final remoteVersion = Constant.systemSettings.version;
    final forceUpdate = Constant.systemSettings.forceUpdate;

    context.read<AppUpdateCubit>().checkForUpdates(
      required: remoteVersion,
      forceUpdate: forceUpdate,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _handleBack();
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const StickyStripBannerBar(),
            ClipRect(
              child: AnimatedSize(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeInOut,
                alignment: Alignment.topCenter,
                child: _bottomNavVisible
                    ? const CustomBottomNavigationBar()
                    : const SizedBox(width: double.infinity),
              ),
            ),
            if (!_bottomNavVisible)
              SizedBox(height: MediaQuery.paddingOf(context).bottom),
          ],
        ),
        body: Stack(
          children: [
            BlocListener<AppUpdateCubit, AppUpdateState>(
              listener: (context, state) {
                if (state is AppUpdateAvailable) {
                  VersionUpdateDialog.show(
                    context,
                    availableVersion: state.required,
                    isForceUpdate: state.isMandatory,
                  );
                }
              },
              child: BlocListener<BottomNavCubit, BottomTab>(
                listener: (context, state) {
                  _setBottomNavVisible(true);
                  _pageController.jumpToPage(state.index);
                },
                child: NotificationListener<ScrollNotification>(
                  onNotification: _handleScrollNotification,
                  child: PageView(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      HomeScreen(from: widget.from),
                      const ChatListScreen(),
                      const VideoAdsScreen(),
                      const ItemsScreen(),
                      const ProfileTabScreen(),
                    ],
                  ),
                ),
              ),
            ),
            BlocBuilder<BottomNavCubit, BottomTab>(
              builder: (context, state) {
                if (state == BottomTab.home) {
                  return const PositionedDirectional(
                    end: 16,
                    bottom: 12,
                    child: AppFab(type: FabType.tricolor),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
      ),
    );
  }
}
