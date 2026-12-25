import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:material_ui/material_ui.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart'
    show BitmapDescriptor;
import 'package:path_provider/path_provider.dart';

Future<Uint8List> resizeImage(Uint8List image, int width) async {
  ui.Codec codec = await ui.instantiateImageCodec(image, targetWidth: width);
  ui.FrameInfo fi = await codec.getNextFrame();
  return (await fi.image.toByteData(
    format: ui.ImageByteFormat.png,
  ))!.buffer.asUint8List();
}

/// Kích thước vùng vẽ icon (bằng với kích thước ảnh icon trong assets: 80x80).
const double kMarkerIconBox = 80.0;

/// Tỉ lệ vẽ, phải khớp với imagePixelRatio khi tạo BitmapDescriptor.bytes.
const double kMarkerScale = 2.0;

/// Tỉ lệ vẽ marker điểm dừng; cao hơn để nét trên màn hình mật độ 3x.
const double kPlaceMarkerScale = 3.0;
const double _kVehicleArrowBox = 110.0;

/// Điểm neo của icon mũi tên: luôn là tâm hộp vuông, xoay quanh chính nó.
const Offset kVehicleArrowAnchor = Offset(0.5, 0.5);

/// Khoảng cách (px, theo cùng đơn vị pixel thiết bị với `kMarkerScale`) từ vị
/// trí thực của xe tới điểm bắt đầu vẽ biển số bên dưới, để biển số không bị
/// mũi tên (khi xoay) đè lên.
const double _kVehicleLabelGapPx = 6.0 * kMarkerScale;
const double _kVehicleArrowHalfHeightPx = _kVehicleArrowBox * kMarkerScale / 2;

/// Bề rộng cố định của canvas biển số, không phụ thuộc độ dài chữ, để việc
/// tính anchor không phải làm lại theo từng biển số.
const double _kVehicleLabelWidth = 170.0;

TextPainter _markerTextPainter(
  String text,
  Color textColor, {
  double fontSize = 24,
  double maxWidth = _kVehicleLabelWidth - 8,
}) {
  TextSpan span = TextSpan(
    text: text,
    style: TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.bold,
      color: Colors.black87,
      shadows: const [
        Shadow(offset: Offset(-1.5, -1.5), color: Colors.white),
        Shadow(offset: Offset(1.5, -1.5), color: Colors.white),
        Shadow(offset: Offset(1.5, 1.5), color: Colors.white),
        Shadow(offset: Offset(-1.5, 1.5), color: Colors.white),
      ],
    ),
  );

  TextPainter tp = TextPainter(
    text: span,
    textAlign: TextAlign.center,
    textDirection: ui.TextDirection.ltr,
    maxLines: 1,
    ellipsis: '…',
  );
  tp.layout(maxWidth: maxWidth);

  return tp;
}

/// Vẽ 1 icon của font (Icons.xxx) căn giữa tại [center], tương đương widget Icon.
void _paintIcon(
  Canvas c,
  IconData icon,
  double size,
  Color color,
  Offset center,
) {
  TextPainter tp = TextPainter(
    text: TextSpan(
      text: String.fromCharCode(icon.codePoint),
      style: TextStyle(
        fontSize: size,
        fontFamily: icon.fontFamily,
        package: icon.fontPackage,
        color: color,
      ),
    ),
    textDirection: ui.TextDirection.ltr,
  );
  tp.layout();
  tp.paint(c, center - Offset(tp.width / 2, tp.height / 2));
}

Future<Uint8List> _finishRecording(
  ui.PictureRecorder recorder,
  int width,
  int height,
) async {
  final ui.Picture picture = recorder.endRecording();
  final ui.Image image = await picture.toImage(width, height);
  final ByteData? pngBytes = await image.toByteData(
    format: ui.ImageByteFormat.png,
  );
  return pngBytes!.buffer.asUint8List(
    pngBytes.offsetInBytes,
    pngBytes.lengthInBytes,
  );
}

/// Bitmap mũi tên xe, luôn vẽ hướng lên trên (0 độ) - hướng di chuyển thực tế
/// áp dụng sau, qua `Marker.rotation`, KHÔNG bake vào bitmap này.
/// Kích thước đã tăng lên so với bản cũ theo yêu cầu "to hơn chút".
Future<Uint8List> _createVehicleArrowBitmap(Color vehicleColor) async {
  final double box = _kVehicleArrowBox * kMarkerScale;
  final ui.PictureRecorder recorder = ui.PictureRecorder();
  final Canvas canvas = Canvas(recorder);
  final Offset center = Offset(box / 2, box / 2);

  _paintIcon(canvas, Icons.navigation, 28 * kMarkerScale, Colors.grey, center);
  _paintIcon(canvas, Icons.navigation, 24 * kMarkerScale, vehicleColor, center);

  return _finishRecording(recorder, box.toInt(), box.toInt());
}

/// Bitmap biển số xe: có khoảng đệm trong suốt phía trên để khi ghép anchor,
/// chữ luôn nằm cố định NGAY BÊN DƯỚI mũi tên (không đè lên mũi tên dù mũi
/// tên đang xoay hướng nào), và bản thân marker này không bao giờ xoay.
Future<_PlateBitmap> _createVehiclePlateBitmap(
  String plateNo, {
  Color textColor = Colors.black,
}) async {
  final double canvasWidth = _kVehicleLabelWidth * kMarkerScale;
  final TextPainter tp = _markerTextPainter(
    plateNo,
    textColor,
    maxWidth: canvasWidth - 8 * kMarkerScale,
  );

  // paddingTop = nửa chiều cao mũi tên + khoảng hở mong muốn, để điểm neo
  // (vị trí thực của xe) rơi đúng vào đây, và chữ bắt đầu vẽ ngay bên dưới.
  final double paddingTop = _kVehicleArrowHalfHeightPx + _kVehicleLabelGapPx;
  final double canvasHeight = paddingTop + tp.height + 4 * kMarkerScale;

  final ui.PictureRecorder recorder = ui.PictureRecorder();
  final Canvas canvas = Canvas(recorder);
  tp.paint(canvas, Offset((canvasWidth - tp.width) / 2, paddingTop));

  final Uint8List bytes = await _finishRecording(
    recorder,
    canvasWidth.toInt(),
    canvasHeight.toInt(),
  );

  // Anchor: điểm x luôn ở giữa; điểm y = paddingTop/canvasHeight, tức là vị
  // trí thực của xe nằm ngay tại mép trên vùng chữ (phần padding trong suốt
  // phía trên không hiển thị gì).
  final Offset anchor = Offset(0.5, 0.6);
  return _PlateBitmap(bytes, anchor);
}

class _PlateBitmap {
  final Uint8List bytes;
  final Offset anchor;
  _PlateBitmap(this.bytes, this.anchor);
}

/// Cache bitmap mũi tên theo MÀU trạng thái xe (không phụ thuộc biển số).
/// Vì số màu trạng thái hữu hạn (chạy/nổ máy/tắt máy...), cache này chỉ có
/// vài entry dù có hàng trăm xe -> gần như không bao giờ phải vẽ lại canvas.
class VehicleArrowCache {
  VehicleArrowCache._();
  static final VehicleArrowCache instance = VehicleArrowCache._();

  // Lưu Future (không phải giá trị) để khi nhiều xe cùng màu được vẽ song song
  // (Future.wait), chỉ một lần vẽ canvas chạy, các lời gọi còn lại dùng chung.
  final Map<int, Future<BitmapDescriptor>> _cache = {};

  Future<BitmapDescriptor> getIcon(Color vehicleColor) {
    final int key = vehicleColor.toARGB32();
    return _cache.putIfAbsent(key, () async {
      try {
        final Uint8List bytes = await _createVehicleArrowBitmap(vehicleColor);
        return BitmapDescriptor.bytes(bytes, imagePixelRatio: kMarkerScale);
      } catch (_) {
        _cache.remove(key); // không giữ lại lỗi trong cache, lần sau vẽ lại
        rethrow;
      }
    });
  }

  void clear() => _cache.clear();
}

/// Cache bitmap biển số theo plateNo - mỗi xe chỉ vẽ chữ MỘT LẦN, những lần
/// cập nhật vị trí sau chỉ cần đổi `position` của Marker (rotation luôn = 0).
class VehiclePlateCache {
  VehiclePlateCache._();
  static final VehiclePlateCache instance = VehiclePlateCache._();

  // Lưu Future để các lời gọi song song cho cùng biển số dùng chung một lần vẽ.
  final Map<String, Future<CachedVehiclePlate>> _cache = {};

  Future<CachedVehiclePlate> getIcon(
    String plateNo, {
    Color textColor = Colors.black,
  }) {
    return _cache.putIfAbsent(plateNo, () async {
      try {
        final _PlateBitmap plate = await _createVehiclePlateBitmap(
          plateNo,
          textColor: textColor,
        );
        final BitmapDescriptor descriptor = BitmapDescriptor.bytes(
          plate.bytes,
          imagePixelRatio: kMarkerScale,
        );
        return CachedVehiclePlate(descriptor, plate.anchor);
      } catch (_) {
        _cache.remove(plateNo); // không giữ lại lỗi trong cache, lần sau vẽ lại
        rethrow;
      }
    });
  }

  /// Gọi khi danh sách xe "gần" thay đổi hẳn để tránh cache phình to vô hạn
  /// với những biển số không còn xuất hiện nữa.
  void evictExcept(Iterable<String> plateNosStillVisible) {
    final Set<String> keep = plateNosStillVisible.toSet();
    _cache.removeWhere((key, _) => !keep.contains(key));
  }

  void clear() => _cache.clear();
}

class CachedVehiclePlate {
  final BitmapDescriptor descriptor;
  final Offset anchor;
  CachedVehiclePlate(this.descriptor, this.anchor);
}

// ---------------------------------------------------------------------------
// Bus-stop (place) marker
// ---------------------------------------------------------------------------.

class PlaceIconCache {
  PlaceIconCache._();
  static final PlaceIconCache instance = PlaceIconCache._();

  final Map<String, CachedPlaceIcon> _cache = {};

  Future<CachedPlaceIcon> getIcon({
    required Color lineColor,
    required bool selected,
    required String description,
    required bool showLabel,
  }) async {
    final String key = showLabel
        ? '${lineColor.toARGB32()}_${selected}_label_$description'
        : '${lineColor.toARGB32()}_${selected}_nolabel';

    final CachedPlaceIcon? cached = _cache[key];
    if (cached != null) return cached;

    final CachedPlaceIcon result = await _createPlaceMarker(
      lineColor: lineColor,
      selected: selected,
      label: showLabel ? description : null,
    );

    _cache[key] = result;
    return result;
  }

  void clear() => _cache.clear();
}

class CachedPlaceIcon {
  final BitmapDescriptor descriptor;
  final Offset anchor;
  CachedPlaceIcon(this.descriptor, this.anchor);
}

/// Bán kính (dp) của vòng tròn điểm dừng, tính cả viền trắng.
const double _kPlaceRadius = 11.0;
const double _kPlaceSelectedRadius = 15.0;

/// Phần trống (dp) quanh vòng tròn để bóng đổ và quầng sáng không bị cắt.
const double _kPlaceMargin = 5.0;

/// Vẽ marker điểm dừng: hình tròn màu tuyến, viền trắng, bóng nhẹ và icon xe
/// buýt. Điểm đang chọn to hơn và có quầng màu tuyến. Nếu có [label] thì tên
/// điểm nằm phía trên vòng tròn.
Future<CachedPlaceIcon> _createPlaceMarker({
  required Color lineColor,
  required bool selected,
  String? label,
}) async {
  const double labelGap = 1.0;
  final double radius = selected ? _kPlaceSelectedRadius : _kPlaceRadius;
  final double iconBox = (radius + _kPlaceMargin) * 2;

  final bool hasLabel = label != null && label.isNotEmpty;
  // Vẽ chữ hai lớp (viền trắng rồi tới chữ) để dễ đọc trên mọi nền bản đồ.
  final TextPainter? outline = hasLabel
      ? _placeLabelPainter(label, selected: selected, outline: true)
      : null;
  final TextPainter? text = hasLabel
      ? _placeLabelPainter(label, selected: selected, outline: false)
      : null;

  final double labelHeight = text == null ? 0 : text.height + labelGap;
  final double labelWidth = text == null ? 0 : text.width + 6;
  final int pixelWidth =
      ((labelWidth > iconBox ? labelWidth : iconBox) * kPlaceMarkerScale)
          .ceil();
  final int pixelHeight = ((labelHeight + iconBox) * kPlaceMarkerScale).ceil();
  final double width = pixelWidth / kPlaceMarkerScale;
  final double height = pixelHeight / kPlaceMarkerScale;
  final Offset center = Offset(width / 2, labelHeight + iconBox / 2);

  final ui.PictureRecorder recorder = ui.PictureRecorder();
  final Canvas canvas = Canvas(recorder)..scale(kPlaceMarkerScale);

  if (selected) {
    canvas.drawCircle(
      center,
      radius + 4,
      Paint()..color = lineColor.withValues(alpha: 0.28),
    );
  }
  canvas.drawCircle(
    center + const Offset(0, 1),
    radius,
    Paint()
      ..color = Colors.black.withValues(alpha: 0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5),
  );
  canvas.drawCircle(center, radius, Paint()..color = Colors.white);
  canvas.drawCircle(center, radius - 2, Paint()..color = lineColor);
  _paintIcon(
    canvas,
    Icons.directions_bus,
    radius * 1.15,
    // Tuyến có màu quá sáng thì dùng icon tối để vẫn nhìn rõ.
    lineColor.computeLuminance() > 0.6 ? Colors.black87 : Colors.white,
    center,
  );

  if (outline != null && text != null) {
    final Offset labelOffset = Offset((width - text.width) / 2, 0);
    outline.paint(canvas, labelOffset);
    text.paint(canvas, labelOffset);
  }

  final Uint8List bytes = await _finishRecording(
    recorder,
    pixelWidth,
    pixelHeight,
  );
  final BitmapDescriptor descriptor = BitmapDescriptor.bytes(
    bytes,
    imagePixelRatio: kPlaceMarkerScale,
    width: width,
    height: height,
  );
  return CachedPlaceIcon(descriptor, Offset(0.5, center.dy / height));
}

TextPainter _placeLabelPainter(
  String label, {
  required bool selected,
  required bool outline,
}) {
  const Color textColor = Color(0xFF3C4043);
  return TextPainter(
    text: TextSpan(
      text: label,
      style: TextStyle(
        fontSize: selected ? 13 : 11.5,
        height: 1.15,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        color: outline ? null : textColor,
        foreground: outline
            ? (Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 3
                ..strokeJoin = StrokeJoin.round
                ..color = Colors.white)
            : null,
      ),
    ),
    textAlign: TextAlign.center,
    textDirection: ui.TextDirection.ltr,
    maxLines: 2,
    ellipsis: '…',
  )..layout(maxWidth: 120);
}

Future<Uint8List> createCustomMarkerBitmap(
  Uint8List bytes,
  String text,
  Color textColor,
) async {
  ui.PictureRecorder recorder = ui.PictureRecorder();
  Canvas c = Canvas(recorder);

  final Paint paint = Paint()
    ..color = Colors.red
    ..strokeWidth = 2.0
    ..strokeCap = StrokeCap.butt
    ..style = PaintingStyle.stroke;

  final Completer<ui.Image> completer = Completer();
  ui.decodeImageFromList(bytes, (ui.Image img) {
    return completer.complete(img);
  });
  ui.Image image = await completer.future;

  c.drawImage(image, Offset.zero, paint);

  TextPainter tp = _markerTextPainter(text, textColor);
  tp.paint(c, const Offset(95.0, 20.0));

  return _finishRecording(
    recorder,
    tp.width.toInt() + 150,
    tp.height.toInt() + 60,
  );
}

Future<Uint8List> textToImage(String text, double fontSize) async {
  ui.PictureRecorder recorder = ui.PictureRecorder();
  Canvas c = Canvas(recorder);

  TextSpan span = TextSpan(
    text: text,
    style: TextStyle(
      color: Colors.black,
      fontSize: fontSize,
      fontWeight: ui.FontWeight.bold,
    ),
  );
  TextPainter tp = TextPainter(
    text: span,
    textAlign: TextAlign.left,
    textDirection: ui.TextDirection.ltr,
  );
  tp.layout();
  tp.paint(c, const Offset(0.0, 20.0));

  return _finishRecording(recorder, tp.width.toInt(), tp.height.toInt() + 20);
}

Future<void> saveParkingPhotoToCache(int parkingID, Uint8List? result) async {
  final Directory temp = await getTemporaryDirectory();
  final File imageFile = File('${temp.path}/images/parkings/$parkingID.png');

  if (await imageFile.exists()) {
    await imageFile.delete();
  }

  await imageFile.create(recursive: true);

  if (result != null) {
    await imageFile.writeAsBytes(result);
  }
}

Future<void> deleteParkingPhotoFromCache(int parkingID) async {
  final Directory temp = await getTemporaryDirectory();
  final File imageFile = File('${temp.path}/images/parkings/$parkingID.png');

  if (await imageFile.exists()) {
    await imageFile.delete();
  }
}
