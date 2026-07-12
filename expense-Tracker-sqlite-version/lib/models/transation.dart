class Transaction {
  int? id;
  String? title;
  String? date;
  double? amount;

  Transaction({this.id, this.title, this.amount, this.date});

  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'] as int?,
      title: map['title'] as String?,
      amount: (map['amount'] as num?)?.toDouble(),
      date: map['date'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'amount': amount,
      'date': date,
    };
  }
}
