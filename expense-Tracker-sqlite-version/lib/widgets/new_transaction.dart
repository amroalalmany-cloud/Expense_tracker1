import 'package:exam/db/database_helper.dart';
import 'package:exam/main.dart';
import 'package:exam/models/transation.dart';
import 'package:flutter/material.dart';

class NewTransaction extends StatefulWidget {
  const NewTransaction({super.key});

  @override
  State<NewTransaction> createState() => _NewTransactionState();
}

class _NewTransactionState extends State<NewTransaction> {

  var title = TextEditingController();
  var amount = TextEditingController();
  DateTime? selectedDate;

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  String _formatDate(DateTime date) {
    return '${_months[date.month - 1]} ${date.day}, ${date.year}';
  }

  void pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

void addTx(TextEditingController title, TextEditingController amount) async {
  final parsedAmount = double.tryParse(amount.text);
  if (title.text.isEmpty || parsedAmount == null) {
    return;
  }

  final newTrans = Transaction(
    title: title.text,
    amount: parsedAmount,
    date: _formatDate(selectedDate ?? DateTime.now()),
  );
  await DatabaseHelper.instance.insertTransaction(newTrans);

  title.clear();
  amount.clear();

  if (mounted) {
    Navigator.of(context).pop();
  }
}

  @override
  Widget build(BuildContext context) {
    return Padding(
              padding: const EdgeInsets.symmetric(vertical:15.0,horizontal: 10),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(
                    children: [
                      TextFormField(
                        controller: title,
                         keyboardType: TextInputType.text,
                        decoration: InputDecoration(
                          labelText: 'Title',
                          labelStyle: TextStyle(color: Colors.grey,fontSize: 11)
                        ),
                      ),
                   
                   TextFormField(
                    controller: amount,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Amount',
                      labelStyle: TextStyle(color: Colors.grey,fontSize: 11)
                    ),
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  Row(
                    children: [
                      Text(
                        selectedDate == null
                            ? 'No Date Chosen!'
                            : _formatDate(selectedDate!),
                        style: TextStyle(fontSize: 12,fontWeight: FontWeight.w400),
                      ),
                      TextButton(
                      onPressed: pickDate,
                      child: Text('Choose Date',style: TextStyle(fontSize: 9,
                      fontWeight: FontWeight.bold)),)
                    ],
                  ),
                   ],
                  ),
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5)
                        ),
                        backgroundColor: const Color(0xFF7C3AED),
                      ),
                      onPressed: ()async{
                       addTx(title,amount);
                      },
                    child: Text('Add Transaction',style: TextStyle(color:Colors.white,fontSize: 14 ))
                    ),
                  )
                ],
              ),
            
          );
  }
}