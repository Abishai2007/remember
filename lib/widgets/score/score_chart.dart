import 'package:charts_flutter/flutter.dart';
import 'package:flutter/material.dart';

class ScoreChart extends StatelessWidget {
  final List<Series<dynamic, String>> seriesList;
  final int labelRotation;

  ScoreChart(this.seriesList, {Key? key, this.labelRotation = 0})
      : super(key: key);

  @override
  Widget build(BuildContext ctx) {
    return BarChart(
      seriesList,
      domainAxis: OrdinalAxisSpec(
        renderSpec: SmallTickRendererSpec(
          labelRotation: labelRotation,
          labelStyle: TextStyleSpec(color: _legendColor(ctx)),
          lineStyle: LineStyleSpec(color: _legendColor(ctx)),
        ),
      ),
      primaryMeasureAxis: NumericAxisSpec(
          renderSpec: GridlineRendererSpec(
              labelStyle: TextStyleSpec(color: _legendColor(ctx)),
              lineStyle: LineStyleSpec(color: _legendColor(ctx)))),
      animate: false,
      barRendererDecorator: BarLabelDecorator<String>(),
    );
  }

  Color _legendColor(BuildContext ctx) => ColorUtil.fromDartColor(
      Theme.of(ctx).colorScheme.onBackground.withOpacity(0.64));
}
