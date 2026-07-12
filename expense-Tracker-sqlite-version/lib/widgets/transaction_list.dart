import 'package:exam/db/database_helper.dart';
import 'package:exam/models/transation.dart';
import 'package:flutter/material.dart';

const kPrimaryPurple = Color(0xFF7C3AED);
const kSecondaryPurple = Color(0xFFA78BFA);

class TransactionList extends StatefulWidget {
  final List<Transaction>? transactions;
  final Future<void> Function()? onChanged;
  const TransactionList({super.key, this.transactions, this.onChanged});

  @override
  State<TransactionList> createState() => _TransactionListState();
}

class _TransactionListState extends State<TransactionList> {



  @override
  Widget build(BuildContext context) {
      List<Transaction> transactions = widget.transactions!;
    return  ListView.builder(
             itemCount: transactions.length,
             reverse: true,
             shrinkWrap: true,
             physics: NeverScrollableScrollPhysics(),
              itemBuilder: (ctx,i){
                var transaction = transactions[i];
                return SizedBox(
                  child: Card(
                    color: Colors.white,
                    child: ListTile(
                      minTileHeight: 70,
                        leading: CircleAvatar(
                        radius: 30,
                        backgroundColor: kPrimaryPurple,
                        child: Text('\$${transaction.amount}',style: TextStyle(color: Colors.white,fontSize: 10,fontWeight: FontWeight.w100),),
                      ),
                      title: Text(transaction.title!,style: TextStyle(fontSize: 13,fontWeight: FontWeight.bold),),
                      subtitle:  Text(transaction.date.toString(),style: TextStyle(color: Colors.grey,fontSize: 9,fontWeight: FontWeight.w500),),
                    trailing: IconButton(onPressed: () async{
                      if (transaction.id != null) {
                        await DatabaseHelper.instance
                            .deleteTransaction(transaction.id!);
                      }
                      await widget.onChanged?.call();
                    }, icon: Icon(Icons.delete,color: kSecondaryPurple,)),
                    ),
                  ),
                );
              },
            );
  }
}
