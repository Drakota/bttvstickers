import 'package:bttvstickers/constants.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

class NavBar extends StatelessWidget implements PreferredSizeWidget {
  final bool small;
  final bool centerTitle;
  final Widget? title;
  final Widget? leading;
  final List<Widget>? actions;

  const NavBar({
    Key? key,
    this.small = false,
    this.centerTitle = false,
    this.title,
    this.leading,
    this.actions,
  }) : super(key: key);

  @override
  Size get preferredSize =>
      Size.fromHeight(!small ? kNavBarHeight : kSmallNavBarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: !small
          ? Theme.of(context).colorScheme.surfaceContainer
          : Colors.transparent,
      elevation: !small ? kNavBarElevation : 0.0,
      systemOverlayStyle: Theme.of(context).brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      centerTitle: centerTitle,
      title: title,
      leading: leading,
      actions: actions,
    );
  }
}
