import 'package:baby_care/core/ui/app_scaffold.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:flutter/material.dart';

class VideoPage extends StatelessWidget {
  const VideoPage({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      'massaj / gimnastika',
      'goldaý oýunlar',
      'kämligiňi mukitler',
      '0-3 aýlyk çaga üçin suratlar',
      'çaga naharlarynyň taýýarlanyşy',
      'kategoriýa',
    ];

    return AppScaffold(
      title: 'video bölümi',
      child: GridView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1,
        ),
        itemBuilder: (_, index) {
          return InkWell(
            onTap: (){
              // context.push(
              //   '/articles/${a.id}?title=${Uri.encodeComponent(a.title ?? '')}',
              // );
            },
            borderRadius: BorderRadius.circular(16),

            child: Container(
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Center(
                child: Text(
                  items[index],
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
