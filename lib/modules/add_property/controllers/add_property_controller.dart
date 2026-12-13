import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/property_model.dart';
import '../../../data/models/flat_attributes.dart';
import '../../../data/models/land_attributes.dart';
import '../../../data/repositories/property_repository.dart';
import '../../../data/repositories/auth_repository.dart';

class AddPropertyController extends GetxController {
  final PropertyRepository propertyRepo = Get.find<PropertyRepository>();
  final AuthRepository authRepo = Get.find<AuthRepository>();

  final formKey = GlobalKey<FormState>();
  final isLoading = false.obs;

  // Basic Information
  final propertyType = 'Flat'.obs; // Flat or Land
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final priceController = TextEditingController();
  final sizeController = TextEditingController();
  final sizeUnit = 'sqft'.obs; // sqft or Katha
  final selectedDivision = 'Dhaka'.obs;
  final districtController = TextEditingController(text: 'Dhaka');
  final areaController = TextEditingController();
  final addressController = TextEditingController();

  // Flat Attributes
  final bedrooms = 3.obs;
  final bathrooms = 3.obs;
  final balconies = 2.obs;
  final floorNumberController = TextEditingController(text: '5');
  final totalFloorsController = TextEditingController(text: '10');
  final facingDirection = 'South'.obs;
  final buildingNameController = TextEditingController();
  final yearBuiltController = TextEditingController(text: '2023');
  final parkingAvailable = true.obs;
  final isFurnished = false.obs;
  final hasLift = true.obs;
  final hasGenerator = true.obs;

  // Land Attributes
  final plotNumberController = TextEditingController();
  final dimensionsController = TextEditingController(text: '50 x 70 ft');
  final roadAccessWidthController = TextEditingController(text: '30');
  final boundaryNorthController = TextEditingController(text: 'Road');
  final boundarySouthController = TextEditingController(text: 'Adjacent Plot');
  final boundaryEastController = TextEditingController(text: 'Plot #');
  final boundaryWestController = TextEditingController(text: 'Plot #');
  final landType = 'Residential'.obs;
  final soilType = 'Solid Red Soil'.obs;
  final hasElectricity = true.obs;
  final hasGas = false.obs;
  final isDemarcated = true.obs;

  // Image URLs
  final images = <String>[
    'https://images.unsplash.com/photo-1600585154340-be6161a56a0c?w=800',
    'https://images.unsplash.com/photo-1600566753376-12c8ab7fb75b?w=800',
  ].obs;

  void setPropertyType(String type) {
    propertyType.value = type;
    if (type == 'Land') {
      sizeUnit.value = 'Katha';
    } else {
      sizeUnit.value = 'sqft';
    }
  }

  void addImage(String url) {
    if (url.isNotEmpty) {
      images.add(url);
    }
  }

  void removeImage(int index) {
    if (images.length > 1) {
      images.removeAt(index);
    }
  }

  Future<void> submitListing({bool isDraft = false}) async {
    if (!isDraft && !formKey.currentState!.validate()) return;

    isLoading.value = true;
    try {
      final user = authRepo.currentUser.value;
      final newId = 'PROP-${DateTime.now().millisecondsSinceEpoch % 10000}';

      FlatAttributes? flatAttrs;
      LandAttributes? landAttrs;

      if (propertyType.value == 'Flat') {
        flatAttrs = FlatAttributes(
          bedrooms: bedrooms.value,
          bathrooms: bathrooms.value,
          balconies: balconies.value,
          floorNumber: int.tryParse(floorNumberController.text) ?? 1,
          totalFloors: int.tryParse(totalFloorsController.text) ?? 10,
          facingDirection: facingDirection.value,
          buildingName: buildingNameController.text.trim(),
          yearBuilt: int.tryParse(yearBuiltController.text) ?? 2023,
          parkingAvailable: parkingAvailable.value,
          isFurnished: isFurnished.value,
          hasLift: hasLift.value,
          hasGenerator: hasGenerator.value,
        );
      } else {
        landAttrs = LandAttributes(
          plotNumber: plotNumberController.text.trim(),
          dimensions: dimensionsController.text.trim(),
          roadAccessWidthFeet: double.tryParse(roadAccessWidthController.text) ?? 30.0,
          boundaryNorth: boundaryNorthController.text.trim(),
          boundarySouth: boundarySouthController.text.trim(),
          boundaryEast: boundaryEastController.text.trim(),
          boundaryWest: boundaryWestController.text.trim(),
          landType: landType.value,
          soilType: soilType.value,
          hasElectricityConnection: hasElectricity.value,
          hasGasConnection: hasGas.value,
          isDemarcated: isDemarcated.value,
        );
      }

      final newProperty = PropertyModel(
        id: newId,
        sellerId: user?.id ?? 'USR-SELLER-01',
        sellerName: user?.name ?? 'Salma Khan',
        sellerPhone: user?.phone ?? '+880 1819 222333',
        sellerEmail: user?.email ?? 'seller@pms.com',
        title: titleController.text.trim().isNotEmpty ? titleController.text.trim() : 'Property $newId',
        description: descriptionController.text.trim(),
        propertyType: propertyType.value,
        price: double.tryParse(priceController.text) ?? 15000000,
        size: double.tryParse(sizeController.text) ?? (propertyType.value == 'Flat' ? 1500 : 5),
        sizeUnit: sizeUnit.value,
        division: selectedDivision.value,
        district: districtController.text.trim().isNotEmpty ? districtController.text.trim() : 'Dhaka',
        area: areaController.text.trim().isNotEmpty ? areaController.text.trim() : 'Dhanmondi',
        address: addressController.text.trim().isNotEmpty ? addressController.text.trim() : 'Dhaka',
        status: isDraft ? 'Draft' : 'Pending',
        isVerified: false,
        images: images.toList(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        flatAttributes: flatAttrs,
        landAttributes: landAttrs,
      );

      await propertyRepo.addProperty(newProperty);

      Get.back();
      Get.snackbar(
        isDraft ? 'Draft Saved' : 'Listing Submitted',
        isDraft
            ? 'Your property draft has been saved.'
            : 'Your listing is under review by administrator.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade700,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    titleController.dispose();
    descriptionController.dispose();
    priceController.dispose();
    sizeController.dispose();
    districtController.dispose();
    areaController.dispose();
    addressController.dispose();
    floorNumberController.dispose();
    totalFloorsController.dispose();
    buildingNameController.dispose();
    yearBuiltController.dispose();
    plotNumberController.dispose();
    dimensionsController.dispose();
    roadAccessWidthController.dispose();
    boundaryNorthController.dispose();
    boundarySouthController.dispose();
    boundaryEastController.dispose();
    boundaryWestController.dispose();
    super.onClose();
  }
}
