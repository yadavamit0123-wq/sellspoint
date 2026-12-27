import 'package:eClassify/data/cubits/subscription/fetch_user_package_limit_cubit.dart';
import 'package:eClassify/data/model/subscription/subscription_package.dart';
import 'package:eClassify/ui/screens/item/my_item_tab_screen.dart';
import 'package:eClassify/ui/screens/widgets/bottom_navigation_bar/app_fab.dart';
import 'package:eClassify/ui/theme/theme.dart';
import 'package:eClassify/utils/constant.dart';
import 'package:eClassify/utils/custom_text.dart';
import 'package:eClassify/utils/dialogs/no_package_available_dialog.dart';
import 'package:eClassify/utils/extensions/extensions.dart';
import 'package:eClassify/utils/ui_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

String selectItemStatus = "";

class ItemsScreen extends StatefulWidget {
  const ItemsScreen({super.key});

  @override
  State<ItemsScreen> createState() => MyItemState();

  static Route route(RouteSettings routeSettings) {
    return MaterialPageRoute(
      settings: routeSettings,
      builder: (_) => const ItemsScreen(),
    );
  }
}

class MyItemState extends State<ItemsScreen> with TickerProviderStateMixin {
  int offset = 0, total = 0;
  int selectTab = 0;
  bool _awaitingPostNow = false;
  final PageController _pageController = PageController();
  final List<Map<String, String>> sections = [
    {"title": "allAds", "status": ""},
    {"title": "featured", "status": "featured"},
    {"title": "live", "status": Constant.statusApproved},
    {"title": "expired", "status": Constant.statusExpired},
    {"title": "deactivate", "status": Constant.statusInactive},
    {"title": "underReview", "status": Constant.statusReview},
    {"title": "soldOut", "status": Constant.statusSoldOut},
    {"title": "permanentRejected", "status": Constant.statusPermanentRejected},
    {"title": "softRejected", "status": Constant.statusSoftRejected},
    {"title": "resubmitted", "status": Constant.statusResubmitted},
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPostNow() {
    UiUtils.checkUser(
      onNotGuest: () {
        if (context.read<FetchUserPackageLimitCubit>().state
            is FetchUserPackageLimitInProgress) {
          return;
        }
        _awaitingPostNow = true;
        context.read<FetchUserPackageLimitCubit>().fetchUserPackageLimit(
          packageType: SubscriptionPackageType.itemListing,
        );
      },
      context: context,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<FetchUserPackageLimitCubit, FetchUserPackageLimitState>(
      listener: (context, state) {
        if (!_awaitingPostNow) return;
        if (state is FetchUserPackageLimitFailure) {
          _awaitingPostNow = false;
          NoPackageAvailableDialog.show(
            context,
            type: SubscriptionPackageType.itemListing,
          );
        }
        if (state is FetchUserPackageLimitInSuccess) {
          _awaitingPostNow = false;
          AppFab.navigateToAdPosting(context);
        }
      },
      child: Scaffold(
        backgroundColor: context.color.primaryColor,
        appBar: UiUtils.buildAppBar(context, title: "myAds".translate(context)),
        body: Padding(
          padding: Constant.appContentPadding,
          child: Column(
            spacing: 10,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: 40),
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemBuilder: (context, index) {
                    Map<String, String> section = sections[index];
                    return customTab(
                      context,
                      isSelected: (selectTab == index),
                      onTap: () {
                        selectTab = index;
                        selectItemStatus = section["status"]!;
                        //itemScreenCurrentPage = index;
                        setState(() {});
                        _pageController.jumpToPage(index);
                      },
                      name: section['title']!.translate(context),
                    );
                  },
                  separatorBuilder: (context, index) {
                    return const SizedBox(width: 8);
                  },
                  itemCount: sections.length,
                ),
              ),
              Expanded(
                child: PageView(
                  physics: const NeverScrollableScrollPhysics(),
                  onPageChanged: (value) {
                    selectTab = value;
                    setState(() {});
                  },
                  controller: _pageController,
                  children: List.generate(sections.length, (index) {
                    Map section = sections[index];

                    ///Here we pass both but logic will be in the cubit
                    return MyItemTab(getItemsWithStatus: section['status']);
                  }),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: UiUtils.buildButton(
                  context,
                  height: 48,
                  buttonTitle: "postNow".translate(context),
                  onPressed: _onPostNow,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget customTab(
    BuildContext context, {
    required bool isSelected,
    required String name,
    required Function() onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minWidth: 110),
        decoration: BoxDecoration(
          color: (isSelected
              ? (context.color.territoryColor)
              : Colors.transparent),
          border: Border.all(
            color: isSelected
                ? context.color.territoryColor
                : context.color.textLightColor,
          ),
          borderRadius: BorderRadius.circular(11),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: CustomText(
              name,
              color: isSelected
                  ? context.color.buttonColor
                  : context.color.textColorDark,
              fontSize: context.font.large,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
