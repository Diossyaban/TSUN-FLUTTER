/// Marketing opportunity stored in the existing `m_activity` table (§7.1).
class Activity {
  const Activity({
    this.id,
    this.producer = '',
    this.businessDevelopment = '',
    this.typeOfBusiness = '',
    this.clientProspectName = '',
    this.classOfBusiness = '',
    this.placementHandler = '',
    this.effectiveDate,
    this.curr = 'IDR',
    this.estimatedPremium,
    this.percentBrokerage,
    this.estimatedBrokerage,
    this.existingInsurer = '',
    this.existingBroker = '',
    this.closingPossibility,
    this.submitTsun,
    this.proposalStatus = '',
    this.status = 'Open',
    this.remark = '',
    this.email = '',
    this.createdAt,
  });

  final int? id;
  final String producer;
  final String businessDevelopment;
  final String typeOfBusiness;
  final String clientProspectName;
  final String classOfBusiness;
  final String placementHandler;
  final String? effectiveDate;
  final String curr;
  final double? estimatedPremium;
  final double? percentBrokerage;
  final double? estimatedBrokerage;
  final String existingInsurer;
  final String existingBroker;
  final double? closingPossibility;
  final String? submitTsun;
  final String proposalStatus;
  final String status;
  final String remark;
  final String email;
  final String? createdAt;

  static double? _num(dynamic value) {
    if (value == null || value == '') return null;
    if (value is num) return value.toDouble();
    final cleaned = value.toString().replaceAll(RegExp(r'[^0-9.\-]'), '');
    return double.tryParse(cleaned);
  }

  static String? _date(dynamic value) {
    if (value == null) return null;
    final text = value.toString();
    if (text.isEmpty || text.startsWith('0000-00-00')) return null;
    return text.length >= 10 ? text.substring(0, 10) : text;
  }

  factory Activity.fromJson(Map<String, dynamic> json) => Activity(
        id: json['id'] is num
            ? (json['id'] as num).toInt()
            : int.tryParse('${json['id'] ?? ''}'),
        producer: (json['producer'] ?? '').toString(),
        businessDevelopment: (json['business_development'] ?? '').toString(),
        typeOfBusiness: (json['type_of_business'] ?? '').toString(),
        clientProspectName: (json['client_prospect_name'] ?? '').toString(),
        classOfBusiness: (json['class_of_business'] ?? '').toString(),
        placementHandler: (json['placement_handler'] ?? '').toString(),
        effectiveDate: _date(json['effective_date']),
        curr: (json['curr'] ?? 'IDR').toString(),
        estimatedPremium: _num(json['estimated_premium']),
        percentBrokerage: _num(json['percent_brokerage']),
        estimatedBrokerage: _num(json['estimated_brokerage']),
        existingInsurer: (json['existing_insurer'] ?? '').toString(),
        existingBroker: (json['existing_broker'] ?? '').toString(),
        closingPossibility: _num(json['closing_possibility']),
        submitTsun: _date(json['submit_tsun']),
        proposalStatus: (json['proposal_status'] ?? '').toString(),
        status: (json['status'] ?? 'Open').toString(),
        remark: (json['remark'] ?? '').toString(),
        email: (json['email'] ?? '').toString(),
        createdAt: json['created_at']?.toString(),
      );

  Map<String, dynamic> toInputJson() => {
        'producer': producer,
        'business_development': businessDevelopment,
        'type_of_business': typeOfBusiness,
        'client_prospect_name': clientProspectName,
        'class_of_business': classOfBusiness,
        'placement_handler': placementHandler,
        'effective_date': effectiveDate,
        'curr': curr,
        'estimated_premium': estimatedPremium,
        'percent_brokerage': percentBrokerage,
        'estimated_brokerage': estimatedBrokerage,
        'existing_insurer': existingInsurer,
        'existing_broker': existingBroker,
        'closing_possibility': closingPossibility,
        'submit_tsun': submitTsun,
        'proposal_status': proposalStatus,
        'status': status,
        'remark': remark,
      };

  Activity copyWith({int? id}) => Activity(
        id: id ?? this.id,
        producer: producer,
        businessDevelopment: businessDevelopment,
        typeOfBusiness: typeOfBusiness,
        clientProspectName: clientProspectName,
        classOfBusiness: classOfBusiness,
        placementHandler: placementHandler,
        effectiveDate: effectiveDate,
        curr: curr,
        estimatedPremium: estimatedPremium,
        percentBrokerage: percentBrokerage,
        estimatedBrokerage: estimatedBrokerage,
        existingInsurer: existingInsurer,
        existingBroker: existingBroker,
        closingPossibility: closingPossibility,
        submitTsun: submitTsun,
        proposalStatus: proposalStatus,
        status: status,
        remark: remark,
        email: email,
        createdAt: createdAt,
      );
}
