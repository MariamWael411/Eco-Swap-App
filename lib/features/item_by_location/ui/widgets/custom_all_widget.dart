import 'package:eco_swap_app/core/di/di.dart';
import 'package:eco_swap_app/core/services/location_service.dart';
import 'package:eco_swap_app/features/add_item/ui/cubit/item_cubit.dart';
import 'package:eco_swap_app/features/add_item/ui/cubit/item_states.dart';
import 'package:eco_swap_app/features/common/widgets/custom_error_widget.dart';
import 'package:eco_swap_app/features/common/widgets/custom_shimmar.dart';
import 'package:eco_swap_app/features/home/ui/tabs/home/widgets/custom_grid_view_item.dart';
import 'package:eco_swap_app/features/home/ui/tabs/home/widgets/custom_loading_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/app_config.dart';
import '../../../../cubit/theme_cubit.dart';
import '../../../../l10n/app_localizations.dart';

class CustomAllWidget extends StatefulWidget {
  CustomAllWidget({super.key});

  @override
  State<CustomAllWidget> createState() => _CustomAllWidgetState();
}

class _CustomAllWidgetState extends State<CustomAllWidget> {
  var cubit = getIt<ItemCubit>();
  var location = LocationService();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    cubit.getItem();
    cubit.getUserLocation();
  }

  @override
  Widget build(BuildContext context) {
    var isDark = context.read<ThemeCubit>().isDark();
    var width = AppConfig.width(context);
    var height = AppConfig.height(context);

    var theme = Theme.of(context);
    var language = AppLocalizations.of(context)!;
    return BlocBuilder<ItemCubit, ItemStates>(
      bloc: cubit,
      builder: (context, state) {
        if (state.itemStates.isSuccess && !state.isLocationLoading) {
          var data = state.itemStates.data!;
          return data.isEmpty
              ? Center(
                  child: Text(
                    language.no_item_found,
                    style: theme.textTheme.headlineSmall,
                  ),
                )
              : GridView.builder(
                  itemCount: data!.length,

                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 20 / 24,
                    crossAxisSpacing: width * 0.02,
                    mainAxisSpacing: height * 0.02,
                  ),
                  itemBuilder: (BuildContext context, int index) =>
                      CustomGridViewItem(
                        item: data[index],
                        userPosition: state.currentPosition,
                      ),
                );
        } else if (state.itemStates.isError) {
          return Center(
            child: CustomErrorWidget(
              text: state.itemStates.errorMessage!,
              onClick: () {
                cubit.getItem();
                setState(() {});
              },
            ),
          );
        } else {
          return CustomShimmar(
            child: GridView.builder(
              itemCount: 6,

              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 17 / 20,
                crossAxisSpacing: width * 0.02,
                mainAxisSpacing: height * 0.02,
              ),
              itemBuilder: (BuildContext context, int index) =>
                  CustomLoadingContainer(),
            ),
          );
        }
      },
    );
  }
}
