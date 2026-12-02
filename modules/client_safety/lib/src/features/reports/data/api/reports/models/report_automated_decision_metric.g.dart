// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: unnecessary_null_checks, document_ignores

part of 'report_automated_decision_metric.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReportAutomatedDecisionMetric _$ReportAutomatedDecisionMetricFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const [
      'label',
      'value',
      'threshold',
      'unit',
      'comparison_text',
    ],
    requiredKeys: const [
      'label',
      'value',
      'threshold',
      'unit',
      'comparison_text',
    ],
    disallowNullValues: const [
      'label',
      'value',
      'threshold',
      'unit',
      'comparison_text',
    ],
  );
  return ReportAutomatedDecisionMetric(
    label: json['label'] as String,
    value: ReportAutomatedDecisionMetric._read_value(json['value']),
    threshold: ReportAutomatedDecisionMetric._read_threshold(json['threshold']),
    unit: ReportAutomatedDecisionMetric._read_unit(json['unit']),
    comparisonText: json['comparison_text'] as String,
  );
}

Map<String, dynamic> _$ReportAutomatedDecisionMetricToJson(
  ReportAutomatedDecisionMetric instance,
) => <String, dynamic>{
  'label': instance.label,
  'value': ?ReportAutomatedDecisionMetric._write_value(instance.value),
  'threshold': ?ReportAutomatedDecisionMetric._write_threshold(
    instance.threshold,
  ),
  'unit': ?ReportAutomatedDecisionMetric._write_unit(instance.unit),
  'comparison_text': instance.comparisonText,
};
