// import 'package:flutter/material.dart';
//
// import '../../constants/colors/app_colors.dart';
//
// import 'dart:ui';
//
// class BottomNavBar extends StatelessWidget {
//   final ValueChanged<int> onTap;
//   final int currentIndex;
//
//   /// Используем только icon/label из item
//   final List<BottomNavigationBarItem> items;
//
//   const BottomNavBar({
//     super.key,
//     required this.onTap,
//     required this.currentIndex,
//     required this.items,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: EdgeInsets.only(left: 2, right: 2, top: 10),
//       child: ClipRRect(
//         child: BackdropFilter(
//           filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
//           child: Container(
//             height: 80,
//             decoration: BoxDecoration(
//               color: Colors.white.withOpacity(0.92),
//               border: Border.all(color: const Color(0xFFE5E7EB)),
//               //   borderRadius: BorderRadius.circular(14),
//             ),
//             padding: EdgeInsets.only(bottom: 20),
//             child: LayoutBuilder(
//               builder: (context, c) {
//                 final count = items.length;
//                 final itemWidth = c.maxWidth / count;
//
//                 return Stack(
//                   alignment: Alignment.centerLeft,
//                   children: [
//                     // Animated "pill" that moves
//                     AnimatedPositioned(
//                       duration: const Duration(milliseconds: 260),
//                       curve: Curves.easeOutCubic,
//                       left: itemWidth * currentIndex + 2,
//                       top: 4,
//                       bottom: 2,
//                       width: itemWidth - 4,
//                       child: Container(
//                         decoration: BoxDecoration(
//                           color: AppColors.primary,
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                       ),
//                     ),
//
//                     // Items row
//                     Row(
//                       children: List.generate(count, (i) {
//                         final selected = i == currentIndex;
//
//                         return Expanded(
//                           child: InkWell(
//                             onTap: () => onTap(i),
//                             child: Center(
//                               child: AnimatedContainer(
//                                 duration: const Duration(milliseconds: 180),
//                                 curve: Curves.easeOut,
//                                 padding: const EdgeInsets.symmetric(
//                                   horizontal: 0,
//                                   vertical: 0,
//                                 ),
//                                 child: Column(
//                                   mainAxisSize: MainAxisSize.max, // важно
//                                   mainAxisAlignment: MainAxisAlignment.center,
//                                   children: [
//                                     IconTheme(
//                                       data: IconThemeData(
//                                         color: selected
//                                             ? AppColors.surface
//                                             : const Color(0xFF111827),
//                                         size: 20,
//                                       ),
//                                       child: _itemIcon(items[i], selected),
//                                     ),
//                                     if (selected) ...[
//                                       const SizedBox(height: 4),
//                                       Flexible(
//                                         child: Text(
//                                           items[i].label ?? '',
//                                           maxLines: 1,
//                                           overflow: TextOverflow.ellipsis,
//                                           softWrap: false,
//                                           style: const TextStyle(
//                                             fontSize: 12,
//                                             fontWeight: FontWeight.w700,
//                                             color: AppColors.surface,
//                                           ),
//                                         ),
//                                       ),
//                                     ],
//                                   ],
//                                 ),
//                               ),
//                             ),
//                           ),
//                         );
//                       }),
//                     ),
//                   ],
//                 );
//               },
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _itemIcon(BottomNavigationBarItem item, bool selected) {
//     // Берем activeIcon если выбран, иначе icon
//     final w = selected ? item.activeIcon : item.icon;
//     return w;
//   }
// }
