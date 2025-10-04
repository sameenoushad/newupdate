import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:expence_app/controllars/TransactionControllar.dart';

class FilterRow extends StatelessWidget {
  FilterRow({super.key});

  final filters = {
    "Day": Icons.wb_sunny_rounded,
    "Week": Icons.calendar_view_week_rounded,
    "Month": Icons.date_range_rounded,
  };

  final c = Get.find<TransactionController>();

  @override
  Widget build(BuildContext context) {
    return Obx(() => Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: filters.entries.map((e) {
            final isSelected = c.selectedFilter.value == e.key;
            final color = isSelected ? Colors.white : Colors.deepPurple;

            return GestureDetector(
              onTap: () {
                c.selectedFilter.value = e.key;
                c.applyFilter();
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding:
                    const EdgeInsets.symmetric(vertical: 10, horizontal: 18),
                decoration: BoxDecoration(
                  gradient: isSelected
                      ? const LinearGradient(
                          colors: [Colors.deepPurple, Colors.deepPurpleAccent],
                        )
                      : null,
                  color: isSelected ? null : Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.deepPurple, width: 1.2),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                              color: Colors.deepPurple.withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 4))
                        ]
                      : [],
                ),
                child: Row(
                  children: [
                    Icon(e.value, color: color, size: 18),
                    const SizedBox(width: 6),
                    Text(e.key,
                        style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.w600,
                            fontSize: 15)),
                  ],
                ),
              ),
            );
          }).toList(),
        ));
  }
}
