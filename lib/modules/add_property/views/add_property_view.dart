import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/add_property_controller.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../app/theme/app_colors.dart';

class AddPropertyView extends GetView<AddPropertyController> {
  const AddPropertyView({super.key});

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.accentAdaptive(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Property Listing'),
        actions: [
          TextButton(
            onPressed: () => controller.submitListing(isDraft: true),
            child: const Text('Save Draft'),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: controller.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Select Category', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.textPrimary(context))),
                const SizedBox(height: 8),
                Obx(
                  () => Row(
                    children: [
                      _CategoryCard(
                        title: 'Flat / Apartment',
                        icon: Icons.apartment_rounded,
                        isSelected: controller.propertyType.value == 'Flat',
                        onTap: () => controller.setPropertyType('Flat'),
                      ),
                      const SizedBox(width: 12),
                      _CategoryCard(
                        title: 'Land / Plot',
                        icon: Icons.landscape_rounded,
                        isSelected: controller.propertyType.value == 'Land',
                        onTap: () => controller.setPropertyType('Land'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                Text('Basic Information', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.textPrimary(context))),
                const SizedBox(height: 12),
                CustomTextField(
                  controller: controller.titleController,
                  label: 'Property Title',
                  hint: 'e.g. Modern 3BHK Flat in Dhanmondi or 5 Katha Plot in Purbachal',
                  validator: (v) => v == null || v.trim().isEmpty ? 'Please enter a title' : null,
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  controller: controller.descriptionController,
                  label: 'Detailed Description',
                  hint: 'Describe features, neighborhood, access roads, amenities, etc.',
                  maxLines: 4,
                  validator: (v) => v == null || v.trim().isEmpty ? 'Please enter a description' : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: CustomTextField(
                        controller: controller.priceController,
                        label: 'Asking Price (৳ BDT)',
                        hint: 'e.g. 25000000',
                        keyboardType: TextInputType.number,
                        validator: (v) => v == null || v.trim().isEmpty ? 'Enter price' : null,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: CustomTextField(
                        controller: controller.sizeController,
                        label: 'Size',
                        hint: 'e.g. 1850 or 5',
                        keyboardType: TextInputType.number,
                        validator: (v) => v == null || v.trim().isEmpty ? 'Enter size' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                Text('Location Details', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.textPrimary(context))),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Division', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary(context))),
                          const SizedBox(height: 6),
                          Obx(
                            () => DropdownButtonFormField<String>(
                              initialValue: controller.selectedDivision.value,
                              dropdownColor: AppColors.cardBg(context),
                              items: AppConstants.divisions.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                              onChanged: (v) => controller.selectedDivision.value = v ?? 'Dhaka',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: CustomTextField(
                        controller: controller.districtController,
                        label: 'District',
                        hint: 'e.g. Dhaka',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        controller: controller.areaController,
                        label: 'Area / Sector',
                        hint: 'e.g. Gulshan 2 / Sector 3',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: CustomTextField(
                        controller: controller.addressController,
                        label: 'Street / House Address',
                        hint: 'Road 54, House 12',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                Obx(() {
                  if (controller.propertyType.value == 'Flat') {
                    return _FlatAttributesForm(controller: controller);
                  } else {
                    return _LandAttributesForm(controller: controller);
                  }
                }),
                const SizedBox(height: 24),

                Text('Property Photos', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.textPrimary(context))),
                const SizedBox(height: 6),
                Text('Add high quality photos of the interior, exterior and road approach.', style: TextStyle(fontSize: 12, color: AppColors.textSecondary(context))),
                const SizedBox(height: 12),
                Obx(
                  () => SizedBox(
                    height: 90,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: controller.images.length + 1,
                      itemBuilder: (context, index) {
                        if (index == controller.images.length) {
                          return InkWell(
                            onTap: () {
                              controller.addImage('https://images.unsplash.com/photo-1512917774080-9991f1c4c750?w=800');
                              Get.snackbar('Image Added', 'Sample photo added to listing.');
                            },
                            child: Container(
                              width: 90,
                              margin: const EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                color: AppColors.subtleBg(context),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: AppColors.border(context)),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_a_photo_outlined, color: accent),
                                  const SizedBox(height: 4),
                                  Text('+ Add Photo', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: accent)),
                                ],
                              ),
                            ),
                          );
                        }
                        return Stack(
                          children: [
                            Container(
                              width: 90,
                              margin: const EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                image: DecorationImage(image: NetworkImage(controller.images[index]), fit: BoxFit.cover),
                              ),
                            ),
                            Positioned(
                              top: 2,
                              right: 10,
                              child: InkWell(
                                onTap: () => controller.removeImage(index),
                                child: Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                                  child: const Icon(Icons.close, size: 14, color: Colors.white),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                Obx(
                  () => CustomButton(
                    text: 'Submit Listing for Review',
                    isLoading: controller.isLoading.value,
                    onPressed: () => controller.submitListing(isDraft: false),
                    icon: Icons.check_circle_outline_rounded,
                    height: 50,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => controller.submitListing(isDraft: true),
                    child: const Text('Save as Draft'),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.title,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.accentAdaptive(context);

    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: isSelected ? accent.withAlpha(25) : AppColors.subtleBg(context),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? accent : AppColors.border(context),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, size: 28, color: isSelected ? accent : AppColors.textSecondary(context)),
              const SizedBox(height: 6),
              Text(
                title,
                style: TextStyle(
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  color: isSelected ? accent : AppColors.textPrimary(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FlatAttributesForm extends StatelessWidget {
  final AddPropertyController controller;

  const _FlatAttributesForm({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Flat Specifications', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.textPrimary(context))),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Bedrooms', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary(context))),
                  const SizedBox(height: 6),
                  Obx(
                    () => DropdownButtonFormField<int>(
                      initialValue: controller.bedrooms.value,
                      dropdownColor: AppColors.cardBg(context),
                      items: [1, 2, 3, 4, 5, 6].map((b) => DropdownMenuItem(value: b, child: Text('$b Bed'))).toList(),
                      onChanged: (v) => controller.bedrooms.value = v ?? 3,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Bathrooms', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary(context))),
                  const SizedBox(height: 6),
                  Obx(
                    () => DropdownButtonFormField<int>(
                      initialValue: controller.bathrooms.value,
                      dropdownColor: AppColors.cardBg(context),
                      items: [1, 2, 3, 4, 5].map((b) => DropdownMenuItem(value: b, child: Text('$b Bath'))).toList(),
                      onChanged: (v) => controller.bathrooms.value = v ?? 3,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: CustomTextField(
                controller: controller.floorNumberController,
                label: 'Floor Number',
                hint: 'e.g. 5',
                keyboardType: TextInputType.number,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: CustomTextField(
                controller: controller.totalFloorsController,
                label: 'Total Floors',
                hint: 'e.g. 10',
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: CustomTextField(
                controller: controller.buildingNameController,
                label: 'Building Name',
                hint: 'e.g. Pearl Heights',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: CustomTextField(
                controller: controller.yearBuiltController,
                label: 'Year Built',
                hint: 'e.g. 2023',
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Obx(
          () => Column(
            children: [
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Car Parking Space Included', style: TextStyle(fontSize: 13)),
                value: controller.parkingAvailable.value,
                onChanged: (v) => controller.parkingAvailable.value = v ?? true,
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Passenger Elevator / Lift', style: TextStyle(fontSize: 13)),
                value: controller.hasLift.value,
                onChanged: (v) => controller.hasLift.value = v ?? true,
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Full Backup Generator', style: TextStyle(fontSize: 13)),
                value: controller.hasGenerator.value,
                onChanged: (v) => controller.hasGenerator.value = v ?? true,
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Furnished Interior', style: TextStyle(fontSize: 13)),
                value: controller.isFurnished.value,
                onChanged: (v) => controller.isFurnished.value = v ?? false,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LandAttributesForm extends StatelessWidget {
  final AddPropertyController controller;

  const _LandAttributesForm({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Land Specifications', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.textPrimary(context))),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: CustomTextField(
                controller: controller.plotNumberController,
                label: 'Plot Number',
                hint: 'e.g. Plot #42',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: CustomTextField(
                controller: controller.dimensionsController,
                label: 'Plot Dimensions',
                hint: 'e.g. 50 x 70 ft',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        CustomTextField(
          controller: controller.roadAccessWidthController,
          label: 'Front Road Access Width (ft)',
          hint: 'e.g. 30 or 40',
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 12),
        Text('Boundaries', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary(context))),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: CustomTextField(
                controller: controller.boundaryNorthController,
                label: 'North',
                hint: 'Road / Plot',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: CustomTextField(
                controller: controller.boundarySouthController,
                label: 'South',
                hint: 'Adjacent Plot',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Obx(
          () => Column(
            children: [
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Boundary Demarcated with Pillars', style: TextStyle(fontSize: 13)),
                value: controller.isDemarcated.value,
                onChanged: (v) => controller.isDemarcated.value = v ?? true,
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Electricity Line Connected', style: TextStyle(fontSize: 13)),
                value: controller.hasElectricity.value,
                onChanged: (v) => controller.hasElectricity.value = v ?? true,
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Gas Line Access Available', style: TextStyle(fontSize: 13)),
                value: controller.hasGas.value,
                onChanged: (v) => controller.hasGas.value = v ?? false,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
