enum ItemType { obstacle, coin }

class GameItem {
  final String id;
  double x;
  double y;
  final ItemType itemType;
  bool hasCrossed;

  GameItem({
    required this.id,
    required this.x,
    required this.y,
    required this.itemType,
    required this.hasCrossed,
  });

  String getImage(ItemType itemType) {
    switch (itemType) {
      case ItemType.obstacle:
        return "assets/obstacle.png";
      case ItemType.coin:
        return "assets/coin.png";
    }
  }
}
