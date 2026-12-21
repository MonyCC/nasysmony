import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        // This is the theme of your application.
        //
        // TRY THIS: Try running your application with "flutter run". You'll see
        // the application has a purple toolbar. Then, without quitting the app,
        // try changing the seedColor in the colorScheme below to Colors.green
        // and then invoke "hot reload" (save your changes or press the "hot
        // reload" button in a Flutter-supported IDE, or press "r" if you used
        // the command line to start the app).
        //
        // Notice that the counter didn't reset back to zero; the application
        // state is not lost during the reload. To reset the state, use hot
        // restart instead.
        //
        // This works for code too, not just values: Most code changes can be
        // tested with just a hot reload.
        colorScheme: .fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'Flutter Demo Home Page'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  // This widget is the home page of your application. It is stateful, meaning
  // that it has a State object (defined below) that contains fields that affect
  // how it looks.

  // This class is the configuration for the state. It holds the values (in this
  // case the title) provided by the parent (in this case the App widget) and
  // used by the build method of the State. Fields in a Widget subclass are
  // always marked "final".

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  String status = "status";

  TextEditingController? controller_username = TextEditingController();
  TextEditingController? controller_password = TextEditingController();

  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(

      ),
      body: Column(
        children: [
          TextField(controller: controller_username),
          TextField(controller: controller_password),
          OutlinedButton(onPressed: on_sign_in, child: Text("Sign in")),
          OutlinedButton(onPressed: on_sign_up, child: Text("Sign up")),
          Text(status)
        ],
      ),
    );

  }

  void on_sign_in() async {
    final username = controller_username!.text;
    final password = controller_password!.text;

    final dio = Dio();
    try {
      final r = await dio.post(
        'http://localhost:1230/sign_in',
        queryParameters: {
          'username' : username,
          'password' : password,
        },
        options: Options(validateStatus: (s) => true),
      );

      if (r.statusCode == 202) {
        status = "Song Sodamony Success";
        print("Login Success");
      }else if (r.statusCode == 401){
        status = "Login Failed: invalid username or password";
        print("Login Failed: invalid username or password");
      }else{
        status = "Login Failed";
        print("Login Failed");
      }
    } on DioException catch (e){
      status = "Login Failed: ${e.message}";
      print("Login Failed: ${e.message}");
    }

    setState(() {});

  }

  void on_sign_up() async {
    final username = controller_username!.text;
    final password = controller_password!.text;

    final dio = Dio();
    try {
      final r = await dio.post(
        'http://localhost:1230/sign_up',
        queryParameters: {
          'username' : username,
          'password' : password,
        },
        options: Options(validateStatus: (s) => true),
      );

      if (r.statusCode == 201) {
        status = "Sign up Success";
        print("Sign up Success");
      }else if (r.statusCode == 409){
        status = "Sign up Failed: username already exists";
        print("Sign up Failed: username already exists");
      }else{
        status = "Sign up Failed";
        print("Sign up Failed");
      }
    } on DioException catch (e){
      status = "Sign up Failed: ${e.message}";
      print("Sign up Failed: ${e.message}");
    }

    setState(() {});

  }
}