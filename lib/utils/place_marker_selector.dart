import 'package:google_maps_flutter/google_maps_flutter.dart'
    show LatLng, LatLngBounds;
import 'package:skysoft_bus/models/bus_line_model.dart';

/// Số tên điểm dừng tối đa hiện cùng lúc.
///
/// Trên iOS mỗi marker giữ một ảnh riêng; quá nhiều ảnh có chữ có thể làm
/// marker biến mất hoặc hiện sai ảnh.
const int kMaxPlaceLabels = 60;

/// Một điểm dừng sẽ được vẽ lên bản đồ.
class PlaceMarkerItem {
  final BusLine line;
  final Place place;
  final bool selected;
  bool showLabel = false;

  PlaceMarkerItem(this.line, this.place, {required this.selected});
}

/// Chọn các điểm dừng cần vẽ và điểm nào được hiện tên.
List<PlaceMarkerItem> selectPlaceMarkers({
  required List<BusLine> lines,
  required LatLngBounds visibleRegion,
  required List<int> selectedPlaceIds,
  required bool labelsEnabled,
  int maxLabels = kMaxPlaceLabels,
}) {
  // 1. Chỉ lấy điểm trong màn hình; mỗi điểm một lần trên mỗi tuyến.
  final LatLngBounds area = _expand(visibleRegion);
  final List<PlaceMarkerItem> items = [];
  for (final line in lines) {
    final Set<int> addedIds = {};
    for (final place in line.placeMarks) {
      if (area.contains(LatLng(place.y, place.x)) &&
          addedIds.add(place.placeID)) {
        final bool selected = selectedPlaceIds.contains(place.placeID);
        items.add(PlaceMarkerItem(line, place, selected: selected));
      }
    }
  }

  // 2. Ưu tiên điểm đang chọn, rồi tới điểm gần tâm màn hình.
  final LatLng center = _centerOf(visibleRegion);
  items.sort((a, b) {
    if (a.selected != b.selected) return a.selected ? -1 : 1;
    return _squaredDistance(
      a.place,
      center,
    ).compareTo(_squaredDistance(b.place, center));
  });

  // 3. Hiện tên cho các điểm đầu danh sách; điểm chung của nhiều tuyến chỉ
  // hiện tên một lần.
  if (labelsEnabled) {
    final Set<int> labeledIds = {};
    for (final item in items) {
      if (labeledIds.length >= maxLabels) break;
      item.showLabel = labeledIds.add(item.place.placeID);
    }
  }
  return items;
}

/// Nới vùng nhìn thấy thêm 20% mỗi phía để điểm sát mép không bị mất.
LatLngBounds _expand(LatLngBounds bounds) {
  final LatLng sw = bounds.southwest;
  final LatLng ne = bounds.northeast;
  final double latPadding = (ne.latitude - sw.latitude) * 0.2;
  final double lngPadding = (ne.longitude - sw.longitude) * 0.2;
  return LatLngBounds(
    southwest: LatLng(sw.latitude - latPadding, sw.longitude - lngPadding),
    northeast: LatLng(ne.latitude + latPadding, ne.longitude + lngPadding),
  );
}

LatLng _centerOf(LatLngBounds bounds) => LatLng(
  (bounds.southwest.latitude + bounds.northeast.latitude) / 2,
  (bounds.southwest.longitude + bounds.northeast.longitude) / 2,
);

/// Chỉ dùng để so sánh gần/xa, không phải khoảng cách theo mét.
double _squaredDistance(Place place, LatLng point) {
  final double dLat = place.y - point.latitude;
  final double dLng = place.x - point.longitude;
  return dLat * dLat + dLng * dLng;
}
