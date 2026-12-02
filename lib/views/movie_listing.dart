import 'package:flutter/material.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/widgets/nav_drawer.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:southsea_cinema/widgets/primary_button.dart';
import 'package:southsea_cinema/models/basket_item.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';

class MovieListing extends StatefulWidget {
  final Movie movie;
  const MovieListing({
    super.key,
    required this.movie,
  });

  @override
  State<MovieListing> createState() => _MovieListingState();
}

class _MovieListingState extends State<MovieListing> {
  int _ticketQuantity = 0;
  String _orderMessage = '';

  void _addToOrder() {
    if (_ticketQuantity == 0) {
      setState(() {
        _orderMessage = 'Choose at least one ticket.';
      });
    } else {
      BasketRepository.instance.addItem(
        BasketItem(movie: widget.movie, quantity: _ticketQuantity),
      );
      setState(() {
        _orderMessage = '$_ticketQuantity ticket(s) added to your order';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(appTitle),
      ),
      drawer: const NavDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colorScheme.surface,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${widget.movie.title} (${widget.movie.ageRating})',
                    style: TextStyle(
                      color: colorScheme.onSurface,
                      fontSize: 28,
                    ),
                  ),
                  SizedBox(height: 20),
                  Text(
                    widget.movie.synopsis,
                    style: TextStyle(color: colorScheme.onSurface),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Southsea Cinema Room',
              style: TextStyle(color: colorScheme.onSurface),
            ),
            const SizedBox(height: 12),
            Text(
              widget.movie.screeningTime,
              style: TextStyle(color: colorScheme.onSurface),
            ),
            const SizedBox(height: 32),
            Text(
              'Please note that Discounts / Membership Benefits will be applied once you have selected your tickets',
              style: TextStyle(color: colorScheme.onSurface),
            ),
            const SizedBox(height: 16),
            Text(
              'Select Quantities (Up to 5 in total)',
              style: TextStyle(color: colorScheme.onSurface),
            ),
            const SizedBox(height: 32),
            Text(
              'Tickets',
              style: TextStyle(
                color: colorScheme.onSurface,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
            Row(
              children: [
                DropdownMenu<int>(
                  width: 100,
                  initialSelection: _ticketQuantity,
                  menuStyle: MenuStyle(
                    backgroundColor:
                        WidgetStatePropertyAll<Color?>(colorScheme.surface),
                  ),
                  textStyle: TextStyle(color: colorScheme.onSurface),
                  onSelected: (int? value) {
                    if (value != null) {
                      setState(() {
                        _ticketQuantity = value;
                      });
                    }
                  },
                  dropdownMenuEntries: List.generate(
                    6,
                    (quantity) => DropdownMenuEntry<int>(
                      value: quantity,
                      label: '$quantity',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  widget.movie.formattedPrice,
                  style: TextStyle(color: colorScheme.onSurface),
                ),
              ],
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              label: 'ADD TO ORDER',
              onPressed: _addToOrder,
            ),
            const SizedBox(height: 12),
            Text(
              _orderMessage,
              style: TextStyle(color: colorScheme.onSurface),
            ),
          ],
        ),
      ),
    );
  }
}
