import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {},
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                _LogoSection(),
                SizedBox(height: 16),

                SizedBox(height: 50, child: _QuickFiltersSection()),
                SizedBox(height: 20),
                _AdviceBanner(),
                SizedBox(height: 24),
                _PopularArticlesSection(),
                SizedBox(height: 20),
                _QuickTilesSection(),
                SizedBox(height: 20),
                _MiniAdBanner(),
                SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LogoSection extends StatelessWidget {
  const _LogoSection();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text('LOGO', style: Theme.of(context).textTheme.titleLarge),
    );
  }
}

class _QuickFiltersSection extends StatelessWidget {
  const _QuickFiltersSection();

  @override
  Widget build(BuildContext context) {
    final filters = ['Беременность', 'Новорожденный', '0-1 год', '1-3 года'];

    return ListView.builder(
      scrollDirection: Axis.horizontal,
      itemCount: filters.length,
      itemBuilder: (context, index) {
        final e = filters[index];
        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: ActionChip(
            label: Text(e),
            onPressed: () {
              // переход в /articles с фильтром
            },
          ),
        );
      },
    );
  }
}

class _AdviceBanner extends StatelessWidget {
  const _AdviceBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bannerBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Совет дня', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Container(
            height: 120,
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(child: Text('Баннер из админки')),
          ),
        ],
      ),
    );
  }
}

class _PopularArticlesSection extends StatelessWidget {
  const _PopularArticlesSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Популярные статьи',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        Row(
          children: const [
            Expanded(child: _ArticleCard()),
            SizedBox(width: 12),
            Expanded(child: _ArticleCard()),
            SizedBox(width: 12),
            Expanded(child: _ArticleCard()),
          ],
        ),
      ],
    );
  }
}

class _ArticleCard extends StatelessWidget {
  const _ArticleCard();

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {},
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 90,
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Название статьи',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            child: InkWell(
              onTap: () {},
              child: Container(
                padding: EdgeInsets.all(8),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.rectangle,
                  color: AppColors.accentGreen,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text('Читать',style: TextStyle(color: AppColors.textOnPrimary),),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickTilesSection extends StatelessWidget {
  const _QuickTilesSection();

  @override
  Widget build(BuildContext context) {
    final tiles = ['Это нормально?', 'Прикорм', 'Рост и вес', 'Когда к врачу?'];

    return GridView.builder(
      itemCount: tiles.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 2.4,
      ),
      itemBuilder: (_, index) {
        return InkWell(
          onTap: () {},
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Center(
              child: Text(tiles[index], textAlign: TextAlign.center),
            ),
          ),
        );
      },
    );
  }
}

class _MiniAdBanner extends StatelessWidget {
  const _MiniAdBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: const Center(child: Text('Мини рекламный баннер')),
    );
  }
}
