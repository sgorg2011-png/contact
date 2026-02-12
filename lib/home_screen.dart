import 'package:contact/core/assets.dart';
import 'package:contact/core/colors.dart';
import 'package:contact/core/model/contact_model.dart';
import 'package:contact/core/storage_manager.dart';
import 'package:contact/core/widgets/card_item.dart';
import 'package:contact/core/widgets/custom_buttom_sheet.dart';
import 'package:contact/core/widgets/empty_list_widget.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<ContactModel> contacts = [];
  bool isSelectionMode = false;
  final Set<int> selectedIndices = {};

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  Future<void> _loadContacts() async {
    final loadedContacts = await ContactStorage.loadContacts();
    setState(() {
      contacts = loadedContacts;
    });
  }

  void addContact(ContactModel contact) {
    setState(() {
      contacts.add(contact);
    });
    ContactStorage.saveContacts(contacts);
  }

  void toggleSelectionMode() {
    setState(() {
      isSelectionMode = !isSelectionMode;
      selectedIndices.clear();
    });
  }

  void toggleContactSelection(int index) {
    setState(() {
      if (selectedIndices.contains(index)) {
        selectedIndices.remove(index);
      } else {
        selectedIndices.add(index);
      }
    });
  }

  void deleteSelectedContacts() {
    if (selectedIndices.isEmpty) {
      toggleSelectionMode();
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.primary,
        title: const Text(
          'Delete Selected Contacts',
          style: TextStyle(color: AppColors.white),
        ),
        content: Text(
          'Are you sure you want to delete ${selectedIndices.length} contacts?',
          style: const TextStyle(color: AppColors.white),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.white),
            ),
          ),
          TextButton(
            onPressed: () {
              setState(() {

                List<int> sortedIndices = selectedIndices.toList()..sort();
                for (var i = sortedIndices.length - 1; i >= 0; i--) {
                  contacts.removeAt(sortedIndices[i]);
                }
                selectedIndices.clear();
                isSelectionMode = false;
              });
              ContactStorage.saveContacts(contacts);
              Navigator.pop(context);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void deleteContact(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.primary,
        title: const Text(
          'Delete Contact',
          style: TextStyle(color: AppColors.white),
        ),
        content: Text(
          'Are you sure you want to delete ${contacts[index].name}?',
          style: const TextStyle(color: AppColors.white),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.white),
            ),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                contacts.removeAt(index);
              });
              ContactStorage.saveContacts(contacts);
              Navigator.pop(context);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        title: Image.asset(
          AppImages.routeLogo,
          height: 48,
          color: AppColors.cream,
        ),
      ),
      body: contacts.isEmpty
          ? const Center(child: EmptyListWidget())
          : GridView.builder(
              padding: const EdgeInsets.only(
                top: 16,
                bottom: 156,
              ),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.65,
                mainAxisSpacing: 16,
              ),
              itemCount: contacts.length,
              itemBuilder: (context, index) {
                return CardItem(
                  contact: contacts[index],
                  onDelete: () => deleteContact(index),
                  isSelectionMode: isSelectionMode,
                  isSelected: selectedIndices.contains(index),
                  onSelectionChanged: () => toggleContactSelection(index),
                );
              },
            ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (contacts.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: FloatingActionButton(
                heroTag: 'delete_last_btn',
                onPressed: isSelectionMode
                    ? deleteSelectedContacts
                    : toggleSelectionMode,
                backgroundColor: Colors.red,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  isSelectionMode ? Icons.check : Icons.delete,
                  color: AppColors.white,
                ),
              ),
            ),
          FloatingActionButton(
            heroTag: 'add_contact_btn',
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) =>
                    CustomBottomSheet(onAddContact: addContact),
              );
            },
            backgroundColor: AppColors.cream,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.add, color: AppColors.primary, size: 30),
          ),
        ],
      ),
    );
  }
}
