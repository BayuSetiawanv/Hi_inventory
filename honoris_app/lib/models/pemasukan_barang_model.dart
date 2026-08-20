class PemasukanBarang {
  final String? hiJnsBcDoc;
  final String? hiBcNum;
  final String? packingslipid;
  final String? hidate;
  final String? itemid;
  final String? itemname;
  final String? unitid;
  final num? qty;
  final num? amount;
  final String? currencycode;
  final String? vendname;

  PemasukanBarang({
    this.hiJnsBcDoc,
    this.hiBcNum,
    this.packingslipid,
    this.hidate,
    this.itemid,
    this.itemname,
    this.unitid,
    this.qty,
    this.amount,
    this.currencycode,
    this.vendname,
  });

  factory PemasukanBarang.fromJson(Map<String, dynamic> json) {
    return PemasukanBarang(
      hiJnsBcDoc: json['hi_jnsbcdoc']?.toString(),
      hiBcNum: json['hi_bcnum']?.toString(),
      packingslipid: json['packingslipid']?.toString(),
      hidate: json['hidate']?.toString(),
      itemid: json['itemid']?.toString(),
      itemname: json['itemname']?.toString(),
      unitid: json['unitid']?.toString(),
      qty: json['qty'],
      amount: json['amount'],
      currencycode: json['currencycode']?.toString(),
      vendname: json['vendname']?.toString(),
    );
  }
}