import 'package:exam/db/database_helper.dart';
import 'package:exam/models/transation.dart';
import 'package:exam/widgets/new_transaction.dart';
import 'package:exam/widgets/transaction_list.dart';
import 'package:flutter/material.dart';

const kPrimaryPurple = Color(0xFF7C3AED);
const kSecondaryPurple = Color(0xFFA78BFA);
const kBackground = Color(0xFFF5F3FF);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  DatabaseHelper.initFfi();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
    scaffoldBackgroundColor: kBackground,
    colorScheme: ColorScheme.fromSeed(seedColor: kPrimaryPurple),

    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: kPrimaryPurple),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: kPrimaryPurple,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 14,
        ),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(),
    
    ),
      home: const MyHomePage(title: 'Flutter Demo Home Page'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});



  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
 
  final dbHelper = DatabaseHelper.instance;
  List<Transaction> transactions = [];



@override
  void initState() {
    super.initState();
    getTransaction();
  }

Future<void> getTransaction() async {
  final data = await dbHelper.getTransactions();
  setState(() {
    transactions = data;
  });
}


void showBottomSheet()async{
   await showModalBottomSheet(
           shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(top: Radius.circular(20))
                        ),
          context: context, builder: (context){

          return const NewTransaction();

        });
        await getTransaction();
}

  @override
  Widget build(BuildContext context) {
 
    return Scaffold(
      backgroundColor: kBackground,
    appBar: AppBar(
      title: Text('Expense Tracker',style: TextStyle(color: Colors.white),),
      actions: [
        IconButton(onPressed: (){showBottomSheet();}, icon: Icon(Icons.add),color: Colors.white,)
      ],
      backgroundColor: kPrimaryPurple,

    ),
    floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    floatingActionButton: FloatingActionButton(
      shape: CircleBorder(),

      backgroundColor: kSecondaryPurple,
      onPressed: (){
       showBottomSheet();
      },
      child: Icon(Icons.add),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
           
             SizedBox(
                   height: 20,),
          TransactionList(transactions: transactions, onChanged: getTransaction,)
          ],
        ),
      )
    );
  }
}
