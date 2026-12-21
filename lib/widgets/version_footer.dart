import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

class VersionFooter extends StatefulWidget {
  const VersionFooter({Key? key}) : super(key: key);

  @override
  _VersionFooterState createState() => _VersionFooterState();
}

class _VersionFooterState extends State<VersionFooter> {
  late Future<PackageInfo> _futurePackageInfo;

  @override
  void initState() {
    super.initState();
    _futurePackageInfo = PackageInfo.fromPlatform();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PackageInfo>(
      future: _futurePackageInfo,
      builder: (context, snapshot) => Text(
        snapshot.hasData ? "v${snapshot.data!.version}" : "",
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.titleSmall,
      ),
    );
  }
}
