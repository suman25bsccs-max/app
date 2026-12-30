import 'dart:ui';

class FloorRoom {
  const FloorRoom({
    required this.name,
    required this.bounds,
    this.isWetZone = false,
  });

  final String name;
  final Rect bounds;
  final bool isWetZone;
}

class PipeSegment {
  const PipeSegment({
    required this.points,
    this.isMainLine = false,
  });

  final List<Offset> points;
  final bool isMainLine;
}

class HouseFloor {
  const HouseFloor({
    required this.floorNumber,
    required this.name,
    required this.shortLabel,
    required this.subtitle,
    required this.rooms,
    required this.pipes,
  });

  final int floorNumber;
  final String name;
  final String shortLabel;
  final String subtitle;
  final List<FloorRoom> rooms;
  final List<PipeSegment> pipes;
}
