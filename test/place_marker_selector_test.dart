import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:skysoft_bus/models/bus_line_model.dart';
import 'package:skysoft_bus/utils/fields.dart';
import 'package:skysoft_bus/utils/place_marker_selector.dart';

BusLine _line(int id, List<(int, double, double)> places) =>
    BusLine(id, 'T$id')
      ..placeMarks = [
        for (final (placeId, lat, lng) in places)
          Place.fromJson({
            F_PLACE_ID: placeId,
            F_DESCRIPTION: 'P$placeId',
            F_X: lng,
            F_Y: lat,
            F_TEXT_COLOR: 0,
            F_ICON_ID: 0,
          }),
      ];

void main() {
  final region = LatLngBounds(
    southwest: const LatLng(21.0, 105.0),
    northeast: const LatLng(21.1, 105.1),
  );

  List<PlaceMarkerItem> select(
    List<BusLine> lines, {
    List<int> selected = const [],
    bool labels = true,
    int max = kMaxPlaceLabels,
  }) => selectPlaceMarkers(
    lines: lines,
    visibleRegion: region,
    selectedPlaceIds: selected,
    labelsEnabled: labels,
    maxLabels: max,
  );

  test('bỏ điểm ngoài vùng nhìn thấy, giữ điểm sát mép', () {
    final items = select([
      _line(1, [(1, 21.05, 105.05), (2, 21.11, 105.05), (3, 22.0, 105.05)]),
    ]);
    expect(items.map((e) => e.place.placeID), [1, 2]);
  });

  test('giới hạn số tên, ưu tiên điểm chọn rồi điểm gần tâm', () {
    final items = select(
      [
        _line(1, [(1, 21.09, 105.09), (2, 21.06, 105.05), (3, 21.05, 105.05)]),
      ],
      selected: [1],
      max: 2,
    );
    expect(items.map((e) => e.place.placeID), [1, 3, 2]);
    expect(items.map((e) => e.showLabel), [true, true, false]);
  });

  test('điểm chung nhiều tuyến chỉ hiện tên một lần', () {
    final items = select([
      _line(1, [(1, 21.05, 105.05)]),
      _line(2, [(1, 21.05, 105.05)]),
    ]);
    expect(items.length, 2);
    expect(items.where((e) => e.showLabel).length, 1);
  });

  test('không hiện tên khi zoom nhỏ', () {
    final items = select([
      _line(1, [(1, 21.05, 105.05)]),
    ], labels: false);
    expect(items.single.showLabel, isFalse);
  });
}
