import 'package:flutter/foundation.dart';

@immutable
class SpecialExamination {
  final String? type;
  final String? result;
  final String? date;
  final String? notes;

  const SpecialExamination({
    this.type,
    this.result,
    this.date,
    this.notes,
  });

  factory SpecialExamination.fromJson(Map<String, dynamic> json) {
    return SpecialExamination(
      type: json['type'] as String?,
      result: json['result'] as String?,
      date: json['date'] as String?,
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'result': result,
      'date': date,
      'notes': notes,
    };
  }
}

@immutable
class Vaccination {
  final String? name;
  final String? date;
  final String? batch;
  final String? notes;

  const Vaccination({
    this.name,
    this.date,
    this.batch,
    this.notes,
  });

  factory Vaccination.fromJson(Map<String, dynamic> json) {
    return Vaccination(
      name: json['name'] as String?,
      date: json['date'] as String?,
      batch: json['batch'] as String?,
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'date': date,
      'batch': batch,
      'notes': notes,
    };
  }
}

@immutable
class WorkHistory {
  final String? company;
  final String? position;
  final String? startDate;
  final String? endDate;
  final String? exposures;

  const WorkHistory({
    this.company,
    this.position,
    this.startDate,
    this.endDate,
    this.exposures,
  });

  factory WorkHistory.fromJson(Map<String, dynamic> json) {
    return WorkHistory(
      company: json['company'] as String?,
      position: json['position'] as String?,
      startDate: json['startDate'] as String?,
      endDate: json['endDate'] as String?,
      exposures: json['exposures'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'company': company,
      'position': position,
      'startDate': startDate,
      'endDate': endDate,
      'exposures': exposures,
    };
  }
}

@immutable
class WorkRecord {
  final String? currentPosition;
  final String? department;
  final String? startDate;
  final String? workConditions;

  const WorkRecord({
    this.currentPosition,
    this.department,
    this.startDate,
    this.workConditions,
  });

  factory WorkRecord.fromJson(Map<String, dynamic> json) {
    return WorkRecord(
      currentPosition: json['currentPosition'] as String?,
      department: json['department'] as String?,
      startDate: json['startDate'] as String?,
      workConditions: json['workConditions'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'currentPosition': currentPosition,
      'department': department,
      'startDate': startDate,
      'workConditions': workConditions,
    };
  }
}

@immutable
class RespiratorySystem {
  final String? rhino;
  final String? pharynx;
  final String? lungs;
  final String? pleura;

  const RespiratorySystem({
    this.rhino,
    this.pharynx,
    this.lungs,
    this.pleura,
  });

  factory RespiratorySystem.fromJson(Map<String, dynamic> json) {
    return RespiratorySystem(
      rhino: json['rhino'] as String?,
      pharynx: json['pharynx'] as String?,
      lungs: json['lungs'] as String?,
      pleura: json['pleura'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'rhino': rhino,
      'pharynx': pharynx,
      'lungs': lungs,
      'pleura': pleura,
    };
  }
}

@immutable
class CirculatorySystem {
  final String? heartAndVessels;
  final String? pulse;
  final String? bloodPressure;
  final String? varicoseVeins;

  const CirculatorySystem({
    this.heartAndVessels,
    this.pulse,
    this.bloodPressure,
    this.varicoseVeins,
  });

  factory CirculatorySystem.fromJson(Map<String, dynamic> json) {
    return CirculatorySystem(
      heartAndVessels: json['heartAndVessels'] as String?,
      pulse: json['pulse'] as String?,
      bloodPressure: json['bloodPressure'] as String?,
      varicoseVeins: json['varicoseVeins'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'heartAndVessels': heartAndVessels,
      'pulse': pulse,
      'bloodPressure': bloodPressure,
      'varicoseVeins': varicoseVeins,
    };
  }
}

@immutable
class AbdomenDetails {
  final String? stomach;
  final String? intestines;
  final String? liver;
  final String? walls;
  final String? hernias;
  final String? ptosis;

  const AbdomenDetails({
    this.stomach,
    this.intestines,
    this.liver,
    this.walls,
    this.hernias,
    this.ptosis,
  });

  factory AbdomenDetails.fromJson(Map<String, dynamic> json) {
    return AbdomenDetails(
      stomach: json['stomach'] as String?,
      intestines: json['intestines'] as String?,
      liver: json['liver'] as String?,
      walls: json['walls'] as String?,
      hernias: json['hernias'] as String?,
      ptosis: json['ptosis'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'stomach': stomach,
      'intestines': intestines,
      'liver': liver,
      'walls': walls,
      'hernias': hernias,
      'ptosis': ptosis,
    };
  }
}

@immutable
class GenitourinarySystemDetails {
  final String? urinary;
  final String? genital;
  final String? albumin;
  final String? sugar;
  final String? period;

  const GenitourinarySystemDetails({
    this.urinary,
    this.genital,
    this.albumin,
    this.sugar,
    this.period,
  });

  factory GenitourinarySystemDetails.fromJson(Map<String, dynamic> json) {
    return GenitourinarySystemDetails(
      urinary: json['urinary'] as String?,
      genital: json['genital'] as String?,
      albumin: json['albumin'] as String?,
      sugar: json['sugar'] as String?,
      period: json['period'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'urinary': urinary,
      'genital': genital,
      'albumin': albumin,
      'sugar': sugar,
      'period': period,
    };
  }
}

@immutable
class AdditionalFile {
  final String fileName;
  final String gridFsId;
  final String? contentType;

  const AdditionalFile({
    required this.fileName,
    required this.gridFsId,
    this.contentType,
  });

  factory AdditionalFile.fromJson(Map<String, dynamic> json) {
    return AdditionalFile(
      fileName: json['fileName'] as String,
      gridFsId: json['gridFsId'] as String,
      contentType: json['contentType'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fileName': fileName,
      'gridFsId': gridFsId,
      'contentType': contentType,
    };
  }
}

@immutable
class MedicalDocument {
  final int id;
  final String firstName;
  final String lastName;
  final List<AdditionalFile>? additionalFiles;

  // Personal Information
  final String? identityNumber;
  final String? phone;
  final String? familyHistoryNote;
  final String? entryDateToCompany;
  final String? gender;
  final String? birthLocation;
  final String? birthDate;
  final String? jobTitle;
  final String? registrationNumber;

  // Medical History
  final String? congenitalDisorders;
  final String? diseases;
  final String? surgicalInterventions;
  final String? workAccidents;
  final String? otherAccidents;
  final String? nonCompensableOccupationalDiseases;
  final String? compensableOccupationalDiseases;
  final String? poisoningOtherThanOccupationalPoisonings;

  // Family History
  final String? ascendantsHistory;
  final String? spouseHistory;
  final String? childrenHistory;
  final String? collateralsHistory;

  // Medical Examination
  final String? medicalExaminationDate;
  final String? doctor;
  final String? teeth;
  final String? integuments;
  final dynamic height; // Can be number or string
  final dynamic weight; // Can be number or string

  // Sensory Systems
  final String? leftEarHearing;
  final String? rightEarHearing;
  final String? leftEyeFarVision;
  final String? rightEyeFarVision;
  final String? leftEyeNearVision;
  final String? rightEyeNearVision;

  // Body Systems
  final String? musculoskeletalSystem;
  final RespiratorySystem? respiratorySystem;
  final CirculatorySystem? circulatorySystem;
  final String? spleen;
  final String? lymphNodes;
  final String? endocrinesGlands;
  final String? neuropsyche;
  final String? tremor;
  final String? balance;
  final String? tendons;
  final String? eyepieces;
  final String? contagiousDiseases;
  final String? serologicalReactions;

  // Additional Details
  final AbdomenDetails? abdomenDetails;
  final GenitourinarySystemDetails? genitourinarySystemDetails;

  // Examinations and Tests
  final List<SpecialExamination>? specialExaminations;
  final List<Vaccination>? vaccinations;
  final String? radiologicalExamination;
  final String? workAbility;
  final String? subjectPresenting;
  final String? medicalConclusions;
  final String? doctorObservations;
  final String? bloodType;
  final String? bloodSign;

  // Work Information
  final List<WorkHistory>? workHistory;
  final WorkRecord? workRecord;

  const MedicalDocument({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.additionalFiles,
    this.identityNumber,
    this.phone,
    this.familyHistoryNote,
    this.entryDateToCompany,
    this.gender,
    this.birthLocation,
    this.birthDate,
    this.jobTitle,
    this.registrationNumber,
    this.congenitalDisorders,
    this.diseases,
    this.surgicalInterventions,
    this.workAccidents,
    this.otherAccidents,
    this.nonCompensableOccupationalDiseases,
    this.compensableOccupationalDiseases,
    this.poisoningOtherThanOccupationalPoisonings,
    this.ascendantsHistory,
    this.spouseHistory,
    this.childrenHistory,
    this.collateralsHistory,
    this.medicalExaminationDate,
    this.doctor,
    this.teeth,
    this.integuments,
    this.height,
    this.weight,
    this.leftEarHearing,
    this.rightEarHearing,
    this.leftEyeFarVision,
    this.rightEyeFarVision,
    this.leftEyeNearVision,
    this.rightEyeNearVision,
    this.musculoskeletalSystem,
    this.respiratorySystem,
    this.circulatorySystem,
    this.spleen,
    this.lymphNodes,
    this.endocrinesGlands,
    this.neuropsyche,
    this.tremor,
    this.balance,
    this.tendons,
    this.eyepieces,
    this.contagiousDiseases,
    this.serologicalReactions,
    this.abdomenDetails,
    this.genitourinarySystemDetails,
    this.specialExaminations,
    this.vaccinations,
    this.radiologicalExamination,
    this.workAbility,
    this.subjectPresenting,
    this.medicalConclusions,
    this.doctorObservations,
    this.bloodType,
    this.bloodSign,
    this.workHistory,
    this.workRecord,
  });

  String get fullName => '$firstName $lastName';

  factory MedicalDocument.fromJson(Map<String, dynamic> json) {
    return MedicalDocument(
      id: json['id'] as int,
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String,
      additionalFiles: (json['additionalFiles'] as List<dynamic>?)
          ?.map((file) => AdditionalFile.fromJson(file as Map<String, dynamic>))
          .toList(),
      identityNumber: json['identityNumber'] as String?,
      phone: json['phone'] as String?,
      familyHistoryNote: json['familyHistoryNote'] as String?,
      entryDateToCompany: json['entryDateToCompany'] as String?,
      gender: json['gender'] as String?,
      birthLocation: json['birthLocation'] as String?,
      birthDate: json['birthDate'] as String?,
      jobTitle: json['jobTitle'] as String?,
      registrationNumber: json['registrationNumber'] as String?,
      congenitalDisorders: json['congenitalDisorders'] as String?,
      diseases: json['diseases'] as String?,
      surgicalInterventions: json['surgicalInterventions'] as String?,
      workAccidents: json['workAccidents'] as String?,
      otherAccidents: json['otherAccidents'] as String?,
      nonCompensableOccupationalDiseases:
          json['nonCompensableOccupationalDiseases'] as String?,
      compensableOccupationalDiseases:
          json['compensableOccupationalDiseases'] as String?,
      poisoningOtherThanOccupationalPoisonings:
          json['poisoningOtherThanOccupationalPoisonings'] as String?,
      ascendantsHistory: json['ascendantsHistory'] as String?,
      spouseHistory: json['spouseHistory'] as String?,
      childrenHistory: json['childrenHistory'] as String?,
      collateralsHistory: json['collateralsHistory'] as String?,
      medicalExaminationDate: json['medicalExaminationDate'] as String?,
      doctor: json['doctor'] as String?,
      teeth: json['teeth'] as String?,
      integuments: json['integuments'] as String?,
      height: json['height'],
      weight: json['weight'],
      leftEarHearing: json['leftEarHearing'] as String?,
      rightEarHearing: json['rightEarHearing'] as String?,
      leftEyeFarVision: json['leftEyeFarVision'] as String?,
      rightEyeFarVision: json['rightEyeFarVision'] as String?,
      leftEyeNearVision: json['leftEyeNearVision'] as String?,
      rightEyeNearVision: json['rightEyeNearVision'] as String?,
      musculoskeletalSystem: json['musculoskeletalSystem'] as String?,
      respiratorySystem: json['respiratorySystem'] != null
          ? RespiratorySystem.fromJson(
              json['respiratorySystem'] as Map<String, dynamic>)
          : null,
      circulatorySystem: json['circulatorySystem'] != null
          ? CirculatorySystem.fromJson(
              json['circulatorySystem'] as Map<String, dynamic>)
          : null,
      spleen: json['spleen'] as String?,
      lymphNodes: json['lymphNodes'] as String?,
      endocrinesGlands: json['endocrinesGlands'] as String?,
      neuropsyche: json['neuropsyche'] as String?,
      tremor: json['tremor'] as String?,
      balance: json['balance'] as String?,
      tendons: json['tendons'] as String?,
      eyepieces: json['eyepieces'] as String?,
      contagiousDiseases: json['contagiousDiseases'] as String?,
      serologicalReactions: json['serologicalReactions'] as String?,
      abdomenDetails: json['abdomenDetails'] != null
          ? AbdomenDetails.fromJson(
              json['abdomenDetails'] as Map<String, dynamic>)
          : null,
      genitourinarySystemDetails: json['genitourinarySystemDetails'] != null
          ? GenitourinarySystemDetails.fromJson(
              json['genitourinarySystemDetails'] as Map<String, dynamic>)
          : null,
      specialExaminations: (json['specialExaminations'] as List<dynamic>?)
          ?.map((exam) =>
              SpecialExamination.fromJson(exam as Map<String, dynamic>))
          .toList(),
      vaccinations: (json['vaccinations'] as List<dynamic>?)
          ?.map((vaccination) =>
              Vaccination.fromJson(vaccination as Map<String, dynamic>))
          .toList(),
      radiologicalExamination: json['radiologicalExamination'] as String?,
      workAbility: json['workAbility'] as String?,
      subjectPresenting: json['subjectPresenting'] as String?,
      medicalConclusions: json['medicalConclusions'] as String?,
      doctorObservations: json['doctorObservations'] as String?,
      bloodType: json['bloodType'] as String?,
      bloodSign: json['bloodSign'] as String?,
      workHistory: (json['workHistory'] as List<dynamic>?)
          ?.map((history) =>
              WorkHistory.fromJson(history as Map<String, dynamic>))
          .toList(),
      workRecord: json['workRecord'] != null
          ? WorkRecord.fromJson(json['workRecord'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'additionalFiles': additionalFiles?.map((file) => file.toJson()).toList(),
      'identityNumber': identityNumber,
      'phone': phone,
      'familyHistoryNote': familyHistoryNote,
      'entryDateToCompany': entryDateToCompany,
      'gender': gender,
      'birthLocation': birthLocation,
      'birthDate': birthDate,
      'jobTitle': jobTitle,
      'registrationNumber': registrationNumber,
      'congenitalDisorders': congenitalDisorders,
      'diseases': diseases,
      'surgicalInterventions': surgicalInterventions,
      'workAccidents': workAccidents,
      'otherAccidents': otherAccidents,
      'nonCompensableOccupationalDiseases': nonCompensableOccupationalDiseases,
      'compensableOccupationalDiseases': compensableOccupationalDiseases,
      'poisoningOtherThanOccupationalPoisonings':
          poisoningOtherThanOccupationalPoisonings,
      'ascendantsHistory': ascendantsHistory,
      'spouseHistory': spouseHistory,
      'childrenHistory': childrenHistory,
      'collateralsHistory': collateralsHistory,
      'medicalExaminationDate': medicalExaminationDate,
      'doctor': doctor,
      'teeth': teeth,
      'integuments': integuments,
      'height': height,
      'weight': weight,
      'leftEarHearing': leftEarHearing,
      'rightEarHearing': rightEarHearing,
      'leftEyeFarVision': leftEyeFarVision,
      'rightEyeFarVision': rightEyeFarVision,
      'leftEyeNearVision': leftEyeNearVision,
      'rightEyeNearVision': rightEyeNearVision,
      'musculoskeletalSystem': musculoskeletalSystem,
      'respiratorySystem': respiratorySystem?.toJson(),
      'circulatorySystem': circulatorySystem?.toJson(),
      'spleen': spleen,
      'lymphNodes': lymphNodes,
      'endocrinesGlands': endocrinesGlands,
      'neuropsyche': neuropsyche,
      'tremor': tremor,
      'balance': balance,
      'tendons': tendons,
      'eyepieces': eyepieces,
      'contagiousDiseases': contagiousDiseases,
      'serologicalReactions': serologicalReactions,
      'abdomenDetails': abdomenDetails?.toJson(),
      'genitourinarySystemDetails': genitourinarySystemDetails?.toJson(),
      'specialExaminations':
          specialExaminations?.map((exam) => exam.toJson()).toList(),
      'vaccinations':
          vaccinations?.map((vaccination) => vaccination.toJson()).toList(),
      'radiologicalExamination': radiologicalExamination,
      'workAbility': workAbility,
      'subjectPresenting': subjectPresenting,
      'medicalConclusions': medicalConclusions,
      'doctorObservations': doctorObservations,
      'bloodType': bloodType,
      'bloodSign': bloodSign,
      'workHistory': workHistory?.map((history) => history.toJson()).toList(),
      'workRecord': workRecord?.toJson(),
    };
  }

  MedicalDocument copyWith({
    int? id,
    String? firstName,
    String? lastName,
    List<AdditionalFile>? additionalFiles,
    String? identityNumber,
    String? phone,
    String? familyHistoryNote,
    String? entryDateToCompany,
    String? gender,
    String? birthLocation,
    String? birthDate,
    String? jobTitle,
    String? registrationNumber,
    String? congenitalDisorders,
    String? diseases,
    String? surgicalInterventions,
    String? workAccidents,
    String? otherAccidents,
    String? nonCompensableOccupationalDiseases,
    String? compensableOccupationalDiseases,
    String? poisoningOtherThanOccupationalPoisonings,
    String? ascendantsHistory,
    String? spouseHistory,
    String? childrenHistory,
    String? collateralsHistory,
    String? medicalExaminationDate,
    String? doctor,
    String? teeth,
    String? integuments,
    dynamic height,
    dynamic weight,
    String? leftEarHearing,
    String? rightEarHearing,
    String? leftEyeFarVision,
    String? rightEyeFarVision,
    String? leftEyeNearVision,
    String? rightEyeNearVision,
    String? musculoskeletalSystem,
    RespiratorySystem? respiratorySystem,
    CirculatorySystem? circulatorySystem,
    String? spleen,
    String? lymphNodes,
    String? endocrinesGlands,
    String? neuropsyche,
    String? tremor,
    String? balance,
    String? tendons,
    String? eyepieces,
    String? contagiousDiseases,
    String? serologicalReactions,
    AbdomenDetails? abdomenDetails,
    GenitourinarySystemDetails? genitourinarySystemDetails,
    List<SpecialExamination>? specialExaminations,
    List<Vaccination>? vaccinations,
    String? radiologicalExamination,
    String? workAbility,
    String? subjectPresenting,
    String? medicalConclusions,
    String? doctorObservations,
    String? bloodType,
    String? bloodSign,
    List<WorkHistory>? workHistory,
    WorkRecord? workRecord,
  }) {
    return MedicalDocument(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      additionalFiles: additionalFiles ?? this.additionalFiles,
      identityNumber: identityNumber ?? this.identityNumber,
      phone: phone ?? this.phone,
      familyHistoryNote: familyHistoryNote ?? this.familyHistoryNote,
      entryDateToCompany: entryDateToCompany ?? this.entryDateToCompany,
      gender: gender ?? this.gender,
      birthLocation: birthLocation ?? this.birthLocation,
      birthDate: birthDate ?? this.birthDate,
      jobTitle: jobTitle ?? this.jobTitle,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      congenitalDisorders: congenitalDisorders ?? this.congenitalDisorders,
      diseases: diseases ?? this.diseases,
      surgicalInterventions:
          surgicalInterventions ?? this.surgicalInterventions,
      workAccidents: workAccidents ?? this.workAccidents,
      otherAccidents: otherAccidents ?? this.otherAccidents,
      nonCompensableOccupationalDiseases: nonCompensableOccupationalDiseases ??
          this.nonCompensableOccupationalDiseases,
      compensableOccupationalDiseases: compensableOccupationalDiseases ??
          this.compensableOccupationalDiseases,
      poisoningOtherThanOccupationalPoisonings:
          poisoningOtherThanOccupationalPoisonings ??
              this.poisoningOtherThanOccupationalPoisonings,
      ascendantsHistory: ascendantsHistory ?? this.ascendantsHistory,
      spouseHistory: spouseHistory ?? this.spouseHistory,
      childrenHistory: childrenHistory ?? this.childrenHistory,
      collateralsHistory: collateralsHistory ?? this.collateralsHistory,
      medicalExaminationDate:
          medicalExaminationDate ?? this.medicalExaminationDate,
      doctor: doctor ?? this.doctor,
      teeth: teeth ?? this.teeth,
      integuments: integuments ?? this.integuments,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      leftEarHearing: leftEarHearing ?? this.leftEarHearing,
      rightEarHearing: rightEarHearing ?? this.rightEarHearing,
      leftEyeFarVision: leftEyeFarVision ?? this.leftEyeFarVision,
      rightEyeFarVision: rightEyeFarVision ?? this.rightEyeFarVision,
      leftEyeNearVision: leftEyeNearVision ?? this.leftEyeNearVision,
      rightEyeNearVision: rightEyeNearVision ?? this.rightEyeNearVision,
      musculoskeletalSystem:
          musculoskeletalSystem ?? this.musculoskeletalSystem,
      respiratorySystem: respiratorySystem ?? this.respiratorySystem,
      circulatorySystem: circulatorySystem ?? this.circulatorySystem,
      spleen: spleen ?? this.spleen,
      lymphNodes: lymphNodes ?? this.lymphNodes,
      endocrinesGlands: endocrinesGlands ?? this.endocrinesGlands,
      neuropsyche: neuropsyche ?? this.neuropsyche,
      tremor: tremor ?? this.tremor,
      balance: balance ?? this.balance,
      tendons: tendons ?? this.tendons,
      eyepieces: eyepieces ?? this.eyepieces,
      contagiousDiseases: contagiousDiseases ?? this.contagiousDiseases,
      serologicalReactions: serologicalReactions ?? this.serologicalReactions,
      abdomenDetails: abdomenDetails ?? this.abdomenDetails,
      genitourinarySystemDetails:
          genitourinarySystemDetails ?? this.genitourinarySystemDetails,
      specialExaminations: specialExaminations ?? this.specialExaminations,
      vaccinations: vaccinations ?? this.vaccinations,
      radiologicalExamination:
          radiologicalExamination ?? this.radiologicalExamination,
      workAbility: workAbility ?? this.workAbility,
      subjectPresenting: subjectPresenting ?? this.subjectPresenting,
      medicalConclusions: medicalConclusions ?? this.medicalConclusions,
      doctorObservations: doctorObservations ?? this.doctorObservations,
      bloodType: bloodType ?? this.bloodType,
      bloodSign: bloodSign ?? this.bloodSign,
      workHistory: workHistory ?? this.workHistory,
      workRecord: workRecord ?? this.workRecord,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MedicalDocument && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'MedicalDocument(id: $id, fullName: $fullName, jobTitle: $jobTitle)';
  }
}
