// import 'package:flutter/material.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:go_router/go_router.dart';
// import 'package:showcaseview/showcaseview.dart';
// import 'package:hasap/core/config/routes/widget_keys_str.dart';
// import 'package:hasap/core/constants/strings/assets_manager.dart';
//
// import '../../constants/colors/app_colors.dart';
// import '../../constants/strings/app_strings.dart';
// import 'bottom_nav_bar_widget.dart';
//
// class ScaffoldWithNestedNavigation extends StatefulWidget {
//   const ScaffoldWithNestedNavigation({
//     Key? key,
//     required this.navigationShell,
//   }) : super(key: key ?? const ValueKey('ScaffoldWithNestedNavigation'));
//   final StatefulNavigationShell navigationShell;
//
//   @override
//   State<ScaffoldWithNestedNavigation> createState() =>
//       _ScaffoldWithNestedNavigationState();
// }
//
// class _ScaffoldWithNestedNavigationState
//     extends State<ScaffoldWithNestedNavigation> {
//   void _goBranch(int index) {
//     widget.navigationShell.goBranch(
//       index,
//       initialLocation: index == widget.navigationShell.currentIndex,
//     );
//   }
//
//   List<BottomNavigationBarItem> items = [];
//
//   @override
//   void initState() {
//     super.initState();
//   }
//
//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
//     items = [
//       BottomNavigationBarItem(
//         label: AppStrings.orders,
//         icon: buildIcon(IconAssets.order),
//         activeIcon: buildIcon(IconAssets.order, color: AppColors.surface),
//       ),
//       BottomNavigationBarItem(
//         label: AppStrings.finance,
//         icon: buildIcon(IconAssets.finance),
//         activeIcon: buildIcon(IconAssets.finance, color: AppColors.surface),
//       ),
//       BottomNavigationBarItem(
//         label: AppStrings.chat,
//         icon: Icon(Icons.chat_outlined,size: 24,),
//         activeIcon: Icon(Icons.chat_sharp,size: 24,),
//       ),
//       BottomNavigationBarItem(
//         label: AppStrings.projects,
//         icon: buildIcon(IconAssets.projects),
//         activeIcon: buildIcon(IconAssets.projects, color: AppColors.surface),
//       ),
//
//       BottomNavigationBarItem(
//         label: AppStrings.menu,
//         icon: buildIcon(IconAssets.menu),
//         activeIcon: buildIcon(IconAssets.menu, color: AppColors.surface),
//       ),
//     ];
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//         extendBody: true,
//         body: widget.navigationShell,
//         bottomNavigationBar: buildBottomWidget());
//   }
//
//   Widget buildBottomWidget() {
//     return Showcase(
//       key: bottomNavBarKey,
//       title: 'Навигация',
//       description: 'Используйте нижнюю панель для перехода между разделами: Заказы, Финансы, Проекты, Контакты и Меню',
//       targetShapeBorder: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.all(Radius.circular(12)),
//       ),
//       child: BottomNavBar(
//         key: const ValueKey('bottomNavBar'),
//         onTap: _goBranch,
//         currentIndex: widget.navigationShell.currentIndex,
//         items: items,
//       ),
//     );
//   }
//
//   Widget buildIcon(String icon, {Color? color}) {
//     return SvgPicture.asset(
//       icon,
//       width: 22,
//       height: 22,
//       colorFilter: ColorFilter.mode(
//         color ?? const Color(0xFF111827),
//         BlendMode.srcIn,
//       ),
//     );
//   }
//
// }
