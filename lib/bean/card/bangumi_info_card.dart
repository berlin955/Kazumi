import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:kazumi/bean/widget/collect_button.dart';
import 'package:kazumi/utils/constants.dart';
import 'package:kazumi/modules/bangumi/bangumi_item.dart';
import 'package:kazumi/bean/card/network_img_layer.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:skeletonizer/skeletonizer.dart';

// 详情页主视觉 - 电影感 Hero 面板
class BangumiInfoCardV extends StatefulWidget {
  const BangumiInfoCardV({
    super.key,
    required this.bangumiItem,
    required this.isLoading,
    required this.showRating,
  });

  final BangumiItem bangumiItem;
  final bool isLoading;
  final bool showRating;

  @override
  State<BangumiInfoCardV> createState() => _BangumiInfoCardVState();
}

class _BangumiInfoCardVState extends State<BangumiInfoCardV> {
  int touchedIndex = -1;

  bool get _hasVoteDistribution =>
      widget.bangumiItem.votesCount.length >= 10 &&
      widget.bangumiItem.votes > 0;

  Widget get voteBarChart {
    final colors = Theme.of(context).colorScheme;
    return SizedBox(
      width: 300,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '评分分布',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  fontSize: 11,
                ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: BarChart(
              duration: const Duration(milliseconds: 80),
              BarChartData(
                borderData: FlBorderData(show: false),
                gridData: const FlGridData(show: false),
                barTouchData: BarTouchData(
                  touchCallback: (FlTouchEvent event, barTouchResponse) {
                    setState(() {
                      if (!event.isInterestedForInteractions ||
                          barTouchResponse == null ||
                          barTouchResponse.spot == null) {
                        touchedIndex = -1;
                        return;
                      }
                      touchedIndex =
                          barTouchResponse.spot!.touchedBarGroupIndex;
                    });
                  },
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => colors.inverseSurface,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      var percentage =
                          widget.bangumiItem.votesCount[groupIndex] /
                              widget.bangumiItem.votes *
                              100;
                      return BarTooltipItem(
                        '${percentage.toStringAsFixed(2)}% (${widget.bangumiItem.votesCount[groupIndex]}人)',
                        TextStyle(color: colors.onInverseSurface),
                      );
                    },
                  ),
                ),
                barGroups: List<BarChartGroupData>.generate(
                  10,
                  (i) => BarChartGroupData(
                    x: i + 1,
                    barRods: [
                      BarChartRodData(
                        toY: widget.bangumiItem.votesCount[i].toDouble(),
                        color: touchedIndex == i
                            ? colors.secondary
                            : colors.primary.withValues(alpha: 0.82),
                        width: 14,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(5),
                        ),
                      )
                    ],
                  ),
                ),
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 26,
                      getTitlesWidget: (value, meta) => SideTitleWidget(
                        meta: meta,
                        space: 6,
                        child: Text(
                          value.toInt().toString(),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ),
                  topTitles: const AxisTitles(),
                  leftTitles: const AxisTitles(),
                  rightTitles: const AxisTitles(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final item = widget.bangumiItem;
    final title = item.nameCn == '' ? item.name : item.nameCn;
    final subtitle = item.nameCn != '' && item.name != item.nameCn
        ? item.name
        : '';
    final tagNames = item.metaTags.isNotEmpty
        ? item.metaTags
        : item.tags.map((tag) => tag.name).toList(growable: false);
    final wide = MediaQuery.sizeOf(context).width >=
        LayoutBreakpoint.compact['width']!;

    return Container(
      height: 300,
      constraints: const BoxConstraints(maxWidth: 1320),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 封面
          AspectRatio(
            aspectRatio: 0.68,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: colors.outline.withValues(alpha: 0.5),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.35),
                    blurRadius: 28,
                    offset: const Offset(0, 14),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Hero(
                  transitionOnUserGestures: true,
                  flightShuttleBuilder:
                      NetworkImgLayer.heroFlightShuttleBuilder,
                  tag: item.id,
                  child: NetworkImgLayer(
                    src: item.images['large'] ?? '',
                    width: 204,
                    height: 300,
                    fadeInDuration: const Duration(milliseconds: 0),
                    fadeOutDuration: const Duration(milliseconds: 0),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 24),
          // 信息区
          Expanded(
            child: Skeletonizer(
              enabled: widget.isLoading,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (subtitle.isNotEmpty || widget.isLoading)
                    Text(
                      widget.isLoading ? 'LOADING' : subtitle.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.6,
                        fontSize: 11,
                      ),
                    ),
                  const SizedBox(height: 6),
                  Text(
                    widget.isLoading ? '加载中' : title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.6,
                      height: 1.12,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (tagNames.isNotEmpty || widget.isLoading)
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        for (final tag
                            in (widget.isLoading ? ['标签'] : tagNames).take(4))
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: colors.outline.withValues(alpha: 0.7),
                              ),
                            ),
                            child: Text(
                              tag,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colors.onSurfaceVariant,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                  const Spacer(),
                  // 数据区:大评分 + 星级 + 元信息
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        widget.isLoading
                            ? '10.0'
                            : widget.showRating
                                ? item.ratingScore.toStringAsFixed(1)
                                : '***',
                        style: theme.textTheme.displaySmall?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -1.2,
                          height: 1,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            RatingBarIndicator(
                              itemCount: 5,
                              rating: widget.showRating && !widget.isLoading
                                  ? item.ratingScore.toDouble() / 2
                                  : 0,
                              itemBuilder: (context, index) => Icon(
                                Icons.star_rounded,
                                color: colors.primary,
                              ),
                              unratedColor:
                                  colors.outline.withValues(alpha: 0.6),
                              itemSize: 16.0,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.isLoading
                                  ? '**** 人评分'
                                  : widget.showRating
                                      ? '${item.votes} 人评分'
                                      : '*** 人评分',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      if (!widget.isLoading) ...[
                        if (item.rank > 0 && widget.showRating)
                          _MetaStat(
                            label: 'RANK',
                            value: '#${item.rank}',
                          ),
                        if (item.airDate.isNotEmpty)
                          _MetaStat(
                            label: '放送开始',
                            value: item.airDate,
                          ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      SizedBox(
                        width: 132,
                        height: 42,
                        child: CollectButton.extend(
                          bangumiItem: item,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // 宽屏:右侧评分分布
          if (wide &&
              widget.showRating &&
              !widget.isLoading &&
              _hasVoteDistribution) ...[
            const SizedBox(width: 24),
            voteBarChart,
          ],
        ],
      ),
    );
  }
}

class _MetaStat extends StatelessWidget {
  const _MetaStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(left: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
              fontSize: 10,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w900,
              letterSpacing: -0.2,
            ),
          ),
        ],
      ),
    );
  }
}
