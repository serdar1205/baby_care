import 'dart:async';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:heroicons_flutter/heroicons_flutter.dart';

import 'gray_loading_indicator.dart';

class HomePageSearchWidget extends StatefulWidget {
  final TextEditingController searchCtrl;
  final Function onSearch;
  final Function? onClear;
  final String? hint;
  final bool? filled;

  const HomePageSearchWidget({
    super.key,
    required this.searchCtrl,
    required this.onSearch,
    this.hint,
    this.onClear,
    this.filled,
  });

  @override
  State<HomePageSearchWidget> createState() => _HomePageSearchWidgetState();
}

class _HomePageSearchWidgetState extends State<HomePageSearchWidget> {
  bool isloading = false;

  Timer? debounce;

  onSearchChange(val) {
    if (debounce?.isActive ?? false) {
      setState(() {});
      debounce?.cancel();
    }
    debounce = Timer(const Duration(seconds: 5), fetch);
  }

  fetch() async {
    setState(() {
      isloading = true;
    });
    await widget.onSearch();
    setState(() {
      isloading = false;
    });
  }

  clear() {
    if (widget.onClear != null) {
      widget.onClear!();
    } else {
      widget.searchCtrl.clear();
      widget.onSearch();
      FocusManager.instance.primaryFocus?.unfocus();
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      autofocus: false,
      controller: widget.searchCtrl,
      onChanged: onSearchChange,
      style: Theme.of(context).textTheme.bodyMedium,
      decoration: InputDecoration(
        prefixIcon: Icon(
          HeroiconsOutline.magnifyingGlass,
          color: AppColors.textSecondary,
        ),
        errorText: null,
        hintText: widget.hint,
        hintStyle: Theme.of(
          context,
        ).textTheme.bodyMedium!.copyWith(color: AppColors.textSecondary),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
        fillColor: AppColors.overlayLight,
        filled: widget.filled ?? false,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.textSecondary),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.textSecondary),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.textSecondary),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.textSecondary),
        ),
        suffixIcon: isloading
            ? Container(
                width: 16,
                alignment: Alignment.center,
                child: SizedBox(
                  height: 16,
                  width: 16,
                  child: GrayLoadingIndicator(size: 16),
                ),
              )
            : widget.searchCtrl.text.isNotEmpty
            ? InkWell(
                borderRadius: BorderRadius.circular(10),

                onTap: clear,
                child: Icon(
                  Icons.clear,
                  color: Theme.of(context).appBarTheme.iconTheme!.color,
                ),
              )
            : null,
      ),
    );
  }
}
