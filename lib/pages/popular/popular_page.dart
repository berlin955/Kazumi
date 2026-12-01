import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:window_manager/window_manager.dart';

import 'package:kazumi/bean/appbar/drag_to_move_bar.dart' as dtb;
import 'package:kazumi/bean/card/bangumi_card.dart';
import 'package:kazumi/bean/card/network_img_layer.dart';
import 'package:kazumi/bean/widget/bangumi_mirror_error_widget.dart';
import 'package:kazumi/bean/widget/kazumi_menu.dart';
import 'package:kazumi/modules/bangumi/bangumi_item.dart';
import 'package:kazumi/pages/popular/popular_controller.dart';
import 'package:kazumi/services/logging/logger.dart';
import 'package:kazumi/services/platform/desktop_window_config.dart';
import 'package:kazumi/utils/constants.dart';
import 'package:kazumi/utils/device.dart';

class PopularPage extends StatefulWidget {
  const PopularPage({
    super.key,
    required this.controller,
  });

  final PopularController controller;

  @override
  State<PopularPage> createState() => _PopularPageState();
}

class _PopularPageState extends State<PopularPage> {
  late final ScrollController scrollController;
  PopularController get popularController => widget.controller;

  @override
  void initState() {
    super.initState();
    scrollController = ScrollController(
      initialScrollOffset: popularController.scrollOffset,
    );
    scrollController.addListener(scrollListener);
    if (popularController.trendList.isEmpty) {
      popularController.queryBangumiByTrend();
    }
  }

  @override
  void dispose() {
    scrollController.removeListener(scrollListener);
    scrollController.dispose();
    super.dispose();
  }

  void scrollListener() {
    popularController.scrollOffset = scrollController.offset;
    if (scrollController.position.pixels >=
            scrollController.position.maxScrollExtent - 360 &&
        !popularController.isLoadingMore) {
      KazumiLogger()
          .i('PopularPageController: Fetching next recommendation batch');
      if (popularController.currentTag != '') {
        popularController.queryBangumiByTag();
      } else {
        popularController.queryBangumiByTrend();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        controller: scrollController,
        slivers: [
          buildSliverAppBar(),
          buildCategoryStrip(),
          SliverToBoxAdapter(
            child: Observer(
              builder: (_) => AnimatedOpacity(
                opacity: popularController.isLoadingMore ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 300),
                child: popularController.isLoadingMore
                    ? const LinearProgressIndicator(minHeight: 3)
                    : const SizedBox(height: 3),
              ),
            ),
          ),
          Observer(builder: (_) {
            if (popularController.isTimeOut) {
              return SliverToBoxAdapter(
                child: SizedBox(
                  height: 420,
                  child: BangumiMirrorErrorWidget(
                    onRetry: () {
                      if (popularController.trendList.isEmpty) {
                        popularController.queryBangumiByTrend();
                      } else {
                        popularController.queryBangumiByTag();
                      }
                    },
                    onSettingsReturned: () {
                      if (mounted) setState(() {});
                    },
                  ),
                ),
              );
            }

            final items = popularController.currentTag == ''
                ? popularController.trendList
                : popularController.bangumiList;
            return SliverMainAxisGroup(
              slivers: [
                if (popularController.currentTag == '' && items.isNotEmpty)
                  buildSpotlight(items),
                buildSectionHeader(items),
                contentGrid(items),
              ],
            );
          }),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: '回到顶部',
        onPressed: () => scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
        ),
        child: const Icon(Icons.arrow_upward),
      ),
    );
  }

  Widget buildSliverAppBar() {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return SliverAppBar(
      pinned: true,
      stretch: true,
      expandedHeight: 132,
      elevation: 0,
      titleSpacing: 0,
      centerTitle: false,
      backgroundColor: theme.scaffoldBackgroundColor,
      actions: buildActions(),
      title: null,
      flexibleSpace: SafeArea(
        child: dtb.DragToMoveArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final double maxExtent = 132 - MediaQuery.paddingOf(context).top;
              final t = (1 -
                      ((constraints.maxHeight - kToolbarHeight) /
                              (maxExtent - kToolbarHeight))
                          .clamp(0.0, 1.0))
                  .clamp(0.0, 1.0);
              final fontWeight = t < 0.5 ? FontWeight.w900 : FontWeight.w700;
              final fontSize = lerpDouble(30, 20, t)!;
              return Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(
                    left: 20,
                    top: 10,
                    bottom: 10,
                    right: 72,
                  ),
                  child: Observer(
                    builder: (_) {
                      final isTrend = popularController.currentTag == '';
                      return KazumiMenuButton(
                        animated: true,
                        style: const MenuStyle(
                          maximumSize: WidgetStatePropertyAll(Size(260, 420)),
                        ),
                        menuChildren: [
                          for (final tag in ['', ...defaultAnimeTags])
                            KazumiMenuItem(
                              label: tag.isEmpty ? '热门番组' : tag,
                              selected: tag == popularController.currentTag,
                              onPressed: () => _selectTag(tag),
                            ),
                        ],
                        builder: (context, toggle) => InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: toggle,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 4,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'KAZUMI  DISCOVER',
                                      style: theme.textTheme.labelMedium
                                          ?.copyWith(
                                        color: colors.onSurfaceVariant,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 1.4,
                                        fontSize: 11,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      isTrend
                                          ? '发现番剧'
                                          : popularController.currentTag,
                                      style: theme.textTheme.headlineMedium!
                                          .copyWith(
                                        fontWeight: fontWeight,
                                        fontSize: fontSize,
                                        letterSpacing: -1.0,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(width: 6),
                                Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: fontSize,
                                  color: theme.iconTheme.color,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget buildCategoryStrip() {
    final tags = ['', ...defaultAnimeTags];
    return SliverToBoxAdapter(
      child: Container(
        height: 62,
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: Theme.of(context)
                  .colorScheme
                  .outline
                  .withValues(alpha: 0.4),
            ),
          ),
        ),
        child: Observer(
          builder: (_) => ListView.separated(
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 10,
            ),
            scrollDirection: Axis.horizontal,
            itemCount: tags.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final tag = tags[index];
              final selected = tag == popularController.currentTag;
              return ChoiceChip(
                label: Text(tag.isEmpty ? '热门番组' : tag),
                selected: selected,
                showCheckmark: false,
                onSelected: (_) => _selectTag(tag),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget buildSpotlight(List<BangumiItem> items) {
    final featured = items.first;
    final picks = items.skip(1).take(5).toList(growable: false);
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 840;
            return TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 520),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) => Opacity(
                opacity: value,
                child: Transform.translate(
                  offset: Offset(0, 18 * (1 - value)),
                  child: child,
                ),
              ),
              child: wide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _SpotlightCard(item: featured)),
                        const SizedBox(width: 16),
                        SizedBox(
                          width: 300,
                          child: _TopPicksPanel(items: picks),
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        _SpotlightCard(item: featured, compact: true),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 148,
                          child: _TopPicksRail(items: picks),
                        ),
                      ],
                    ),
            );
          },
        ),
      ),
    );
  }

  Widget buildSectionHeader(List<BangumiItem> items) {
    final theme = Theme.of(context);
    final title = popularController.currentTag == ''
        ? '本周热门'
        : popularController.currentTag;
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 24,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.3,
                ),
              ),
            ),
            Text(
              '${items.length} 部',
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget contentGrid(List<BangumiItem> bangumiList) {
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final contentWidth = constraints.crossAxisExtent;
        final crossCount = switch (contentWidth) {
          >= 1440 => 8,
          >= 1180 => 7,
          >= 960 => 6,
          >= 720 => 5,
          >= 520 => 4,
          >= 380 => 3,
          _ => 2,
        };
        return SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          sliver: SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              crossAxisCount: crossCount,
              mainAxisExtent: contentWidth / crossCount / 0.68 +
                  MediaQuery.textScalerOf(context).scale(58.0),
            ),
            delegate: SliverChildBuilderDelegate(
              (BuildContext context, int index) {
                return bangumiList.isNotEmpty
                    ? BangumiCardV(bangumiItem: bangumiList[index])
                    : null;
              },
              childCount: bangumiList.isNotEmpty ? bangumiList.length : 10,
            ),
          ),
        );
      },
    );
  }

  List<Widget> buildActions() {
    return <Widget>[
      if (MediaQuery.sizeOf(context).width < LayoutBreakpoint.compact['width']!)
        IconButton(
          tooltip: '搜索',
          onPressed: () => context.pushNamed('/search/'),
          icon: const Icon(Icons.search),
        ),
      IconButton(
        tooltip: '历史记录',
        onPressed: () => context.pushNamed('/settings/history/'),
        icon: const Icon(Icons.history),
      ),
      if (isDesktop() && !DesktopWindowConfig.showWindowButton)
        IconButton(
          tooltip: '退出',
          onPressed: () => windowManager.close(),
          icon: const Icon(Icons.close),
        ),
    ];
  }

  Future<void> _selectTag(String selected) async {
    if (!mounted || selected == popularController.currentTag) return;
    scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
    popularController.setCurrentTag(selected);
    if (selected.isEmpty) {
      popularController.clearBangumiList();
      if (popularController.trendList.isEmpty) {
        await popularController.queryBangumiByTrend();
      }
    } else {
      await popularController.queryBangumiByTag(type: 'init');
    }
  }
}

class _SpotlightCard extends StatelessWidget {
  const _SpotlightCard({
    required this.item,
    this.compact = false,
  });

  final BangumiItem item;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final title = item.nameCn.isEmpty ? item.name : item.nameCn;
    final tagNames = item.metaTags.isNotEmpty
        ? item.metaTags
        : item.tags.map((tag) => tag.name).toList(growable: false);
    final imageUrl = item.images['large'] ?? '';
    final height = compact ? 360.0 : 380.0;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.pushNamed('/info/', arguments: item),
        child: SizedBox(
          height: height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(
                child: NetworkImgLayer(
                  src: imageUrl,
                  width: 900,
                  height: height,
                ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        Colors.black.withValues(alpha: 0.88),
                        Colors.black.withValues(alpha: 0.62),
                        Colors.black.withValues(alpha: 0.16),
                      ],
                      stops: const [0, 0.52, 1],
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.72),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(compact ? 20 : 28),
                child: Row(
                  children: [
                    if (!compact)
                      Hero(
                        tag: 'spotlight-${item.id}',
                        transitionOnUserGestures: true,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: SizedBox(
                            width: 178,
                            height: 274,
                            child: NetworkImgLayer(
                              src: imageUrl,
                              width: 178,
                              height: 274,
                            ),
                          ),
                        ),
                      ),
                    if (!compact) const SizedBox(width: 28),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            '本周焦点',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: colors.primary,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 2.4,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            title,
                            maxLines: compact ? 2 : 3,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.headlineMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -1.0,
                              height: 1.05,
                            ),
                          ),
                          if (item.name.isNotEmpty && item.name != title) ...[
                            const SizedBox(height: 6),
                            Text(
                              item.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: Colors.white.withValues(alpha: 0.68),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _GlassMetric(
                                icon: Icons.star_rounded,
                                label: item.ratingScore > 0
                                    ? item.ratingScore.toStringAsFixed(1)
                                    : '暂无评分',
                              ),
                              if (item.rank > 0)
                                _GlassMetric(
                                  icon: Icons.leaderboard_rounded,
                                  label: 'Rank #${item.rank}',
                                ),
                              if (item.airDate.isNotEmpty)
                                _GlassMetric(
                                  icon: Icons.calendar_month_rounded,
                                  label: item.airDate,
                                ),
                              if (item.votes > 0)
                                _GlassMetric(
                                  icon: Icons.groups_rounded,
                                  label: '${item.votes} 人评分',
                                ),
                            ],
                          ),
                          if (item.summary.isNotEmpty && !compact) ...[
                            const SizedBox(height: 14),
                            Text(
                              item.summary,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: Colors.white.withValues(alpha: 0.78),
                                height: 1.55,
                              ),
                            ),
                          ],
                          if (tagNames.isNotEmpty) ...[
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final tag in tagNames.take(4))
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          Colors.white.withValues(alpha: 0.12),
                                      borderRadius:
                                          BorderRadius.circular(999),
                                      border: Border.all(
                                        color: Colors.white
                                            .withValues(alpha: 0.16),
                                      ),
                                    ),
                                    child: Text(
                                      tag,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 18),
                          Row(
                            children: [
                              FilledButton.icon(
                                onPressed: () => context.pushNamed(
                                  '/info/',
                                  arguments: item,
                                ),
                                icon: const Icon(Icons.play_arrow_rounded),
                                label: const Text('查看详情'),
                              ),
                            ],
                          ),
                        ],
                      ),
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

class _GlassMetric extends StatelessWidget {
  const _GlassMetric({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.34),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _TopPicksPanel extends StatelessWidget {
  const _TopPicksPanel({required this.items});

  final List<BangumiItem> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '热度上升',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < items.length; i++)
              Padding(
                padding: EdgeInsets.only(bottom: i == items.length - 1 ? 0 : 10),
                child: _TopPickTile(item: items[i], index: i + 2),
              ),
          ],
        ),
      ),
    );
  }
}

class _TopPicksRail extends StatelessWidget {
  const _TopPicksRail({required this.items});

  final List<BangumiItem> items;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(width: 10),
      itemBuilder: (context, index) => SizedBox(
        width: 260,
        child: _TopPickTile(item: items[index], index: index + 2),
      ),
    );
  }
}

class _TopPickTile extends StatelessWidget {
  const _TopPickTile({required this.item, required this.index});

  final BangumiItem item;
  final int index;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final title = item.nameCn.isEmpty ? item.name : item.nameCn;
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => context.pushNamed('/info/', arguments: item),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Row(
          children: [
            SizedBox(
              width: 28,
              child: Text(
                '$index',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                width: 54,
                height: 76,
                child: NetworkImgLayer(
                  src: item.images['large'] ?? '',
                  width: 54,
                  height: 76,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.ratingScore > 0
                        ? '${item.ratingScore.toStringAsFixed(1)} 分 · ${item.airDate}'
                        : item.airDate,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
