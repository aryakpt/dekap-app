import 'package:dekap/core/utils/formatters.dart';
import 'package:dekap/features/cycle/domain/entities/cycle_forecast.dart';

String formatRentang(DateRange range) => range.start == range.end
    ? formatTanggalPendek(range.start)
    : '${formatTanggalPendek(range.start)} – ${formatTanggalPendek(range.end)}';
