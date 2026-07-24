/// `@Preview(group: ...)` の値を一元管理する。
///
/// featuresパッケージを追加したら、対応するグループ名をここに1つ追加する。
/// 生文字列を各`_preview.dart`に書かないことで、タイポによる意図しない
/// グルーピングのズレ・パッケージ間での重複を防ぐ。
abstract final class PreviewGroup {
  static const String uiKit = 'ui_kit';
  static const String todo = 'todo';

  /// 重複チェック用。定数を追加したらここにも追加すること。
  static const List<String> values = [uiKit, todo];
}
