
import 'package:flutter/material.dart';
import 'package:projectco/diagnosis_page.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:projectco/up_load_image.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  runApp(EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      path: 'asset/translation',
      fallbackLocale: const Locale('ar'),
      child: const MyApp()));
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return  MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: context.localizationDelegates,
        supportedLocales: context.supportedLocales,
        locale: context.locale,
        title: 'Flutter Demo',
       
        home:  UpLoadImage()
      
    );
  }
}
// todo : add 