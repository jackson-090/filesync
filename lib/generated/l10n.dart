import 'package:flutter/material.dart';

class S {
  static S? _current;
  final String languageCode;

  S(this.languageCode);

  static S get current {
    assert(_current != null,
        'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.');
    return _current!;
  }

  static const LocalizationsDelegate<S> delegate = _SDelegate();

  static const List<Locale> supportedLocales = [
    Locale('en'),
    Locale('zh'),
  ];

  bool get isZh => languageCode == 'zh';

  // ---- Translations ----
  String get appTitle => isZh ? '文件同步' : 'FileSync';
  String get home => isZh ? '首页' : 'Home';
  String get devices => isZh ? '设备' : 'Devices';
  String get transfer => isZh ? '传输' : 'Transfer';
  String get history => isZh ? '历史' : 'History';
  String get settings => isZh ? '设置' : 'Settings';
  String get discoverDevices => isZh ? '发现设备' : 'Discover Devices';
  String get noDevicesFound => isZh ? '未找到设备' : 'No devices found';
  String get searching => isZh ? '搜索中...' : 'Searching...';
  String get connect => isZh ? '连接' : 'Connect';
  String get disconnect => isZh ? '断开连接' : 'Disconnect';
  String get sendFile => isZh ? '发送文件' : 'Send File';
  String get sendFiles => isZh ? '发送文件' : 'Send Files';
  String get sendFolder => isZh ? '发送文件夹' : 'Send Folder';
  String get receiving => isZh ? '接收中' : 'Receiving';
  String get sending => isZh ? '发送中' : 'Sending';
  String get completed => isZh ? '已完成' : 'Completed';
  String get failed => isZh ? '失败' : 'Failed';
  String get cancel => isZh ? '取消' : 'Cancel';
  String get pause => isZh ? '暂停' : 'Pause';
  String get resume => isZh ? '继续' : 'Resume';
  String get file => isZh ? '文件' : 'File';
  String get files => isZh ? '文件' : 'Files';
  String get image => isZh ? '图片' : 'Image';
  String get images => isZh ? '图片' : 'Images';
  String get app => isZh ? '应用' : 'Application';
  String get apps => isZh ? '应用' : 'Applications';
  String get size => isZh ? '大小' : 'Size';
  String get progress => isZh ? '进度' : 'Progress';
  String get speed => isZh ? '速度' : 'Speed';
  String get timeRemaining => isZh ? '剩余时间' : 'Time Remaining';
  String get selectFiles => isZh ? '选择文件' : 'Select Files';
  String get selectFolder => isZh ? '选择文件夹' : 'Select Folder';
  String get destination => isZh ? '目标设备' : 'Destination';
  String get startTransfer => isZh ? '开始传输' : 'Start Transfer';
  String get clearHistory => isZh ? '清除历史' : 'Clear History';
  String get language => isZh ? '语言' : 'Language';
  String get theme => isZh ? '主题' : 'Theme';
  String get compression => isZh ? '压缩' : 'Compression';
  String get encryption => isZh ? '加密' : 'Encryption';
  String get storagePath => isZh ? '存储路径' : 'Storage Path';
  String get about => isZh ? '关于' : 'About';
  String get version => isZh ? '版本' : 'Version';
  String get privacyPolicy => isZh ? '隐私政策' : 'Privacy Policy';
  String get termsOfService => isZh ? '服务条款' : 'Terms of Service';
  String get help => isZh ? '帮助' : 'Help';
  String get feedback => isZh ? '反馈' : 'Feedback';
  String get yes => isZh ? '是' : 'Yes';
  String get no => isZh ? '否' : 'No';
  String get ok => isZh ? '确定' : 'OK';
  String get confirm => isZh ? '确认' : 'Confirm';
  String get error => isZh ? '错误' : 'Error';
  String get warning => isZh ? '警告' : 'Warning';
  String get success => isZh ? '成功' : 'Success';
  String get info => isZh ? '信息' : 'Information';
  String get permissionRequired => isZh ? '需要权限' : 'Permission Required';
  String get permissionDenied => isZh ? '权限被拒绝' : 'Permission Denied';
  String get retry => isZh ? '重试' : 'Retry';
  String get close => isZh ? '关闭' : 'Close';
  String get save => isZh ? '保存' : 'Save';
  String get delete => isZh ? '删除' : 'Delete';
  String get edit => isZh ? '编辑' : 'Edit';
  String get copy => isZh ? '复制' : 'Copy';
  String get paste => isZh ? '粘贴' : 'Paste';
  String get cut => isZh ? '剪切' : 'Cut';
  String get selectAll => isZh ? '全选' : 'Select All';
  String get deselectAll => isZh ? '取消全选' : 'Deselect All';
  String get refresh => isZh ? '刷新' : 'Refresh';
  String get back => isZh ? '返回' : 'Back';
  String get next => isZh ? '下一步' : 'Next';
  String get finish => isZh ? '完成' : 'Finish';
  String get deviceNameLabel => isZh ? '设备名称' : 'Device Name';
  String get darkMode => isZh ? '深色模式' : 'Dark';
  String get lightMode => isZh ? '浅色模式' : 'Light';
  String get transferSettings => isZh ? '传输设置' : 'Transfer Settings';
  String get noHistory => isZh ? '暂无传输记录' : 'No transfer history';
  String get noActiveTransfers => isZh ? '暂无传输任务' : 'No active transfers';
  String get versionLabel => isZh ? '版本号' : 'Version';
  String get addDeviceManually => isZh ? '手动添加设备' : 'Add Device Manually';
  String get ipAddress => isZh ? 'IP 地址' : 'IP Address';
  String get portNumber => isZh ? '端口号' : 'Port';
  String get addDevice => isZh ? '添加' : 'Add';
  String get connectFailed => isZh ? '连接失败' : 'Connection Failed';
  String get cannotReachDevice => isZh ? '无法连接到设备，请检查 IP 和端口是否正确' : 'Cannot reach device, check IP and port';
  String get deviceNameSaved => isZh ? '设备名称已保存' : 'Device name saved';
  String get helpCenter => isZh ? '帮助中心' : 'Help Center';
  String get fileSaveLocation => isZh ? '文件保存位置' : 'File Save Location';
  String get savePathLabel => isZh ? '保存路径' : 'Save Path';
  String get howToFind => isZh ? '查看方法' : 'How to Find';

  static S of(BuildContext context) {
    final S? result = Localizations.of<S>(context, S);
    if (result == null) {
      throw FlutterError(
          'S localization not found. Make sure you have added the S.delegate in your MaterialApp.');
    }
    return result;
  }
}

class _SDelegate extends LocalizationsDelegate<S> {
  const _SDelegate();

  @override
  bool isSupported(Locale locale) => ['en', 'zh'].contains(locale.languageCode);

  @override
  Future<S> load(Locale locale) async {
    S._current = S(locale.languageCode);
    return S._current!;
  }

  @override
  bool shouldReload(_SDelegate old) => false;
}
