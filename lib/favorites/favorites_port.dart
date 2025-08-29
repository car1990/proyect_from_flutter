abstract class FavoritesPort {
  Set<int> getAll();
  bool isFav(int id);
  void toggle(int id);
}
