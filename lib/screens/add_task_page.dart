import 'package:flutter/material.dart';
import 'package:flutter_ui_class/models/card_data_model.dart';
import 'package:flutter_ui_class/providers/task_management_provider.dart';
import 'package:flutter_ui_class/utils/validators.dart';
import 'package:flutter_ui_class/widgets/core_input_field.dart';
import 'package:flutter_ui_class/widgets/password_input_filed.dart';
import 'package:provider/provider.dart';

class AddTaskPage extends StatefulWidget {
  const AddTaskPage({super.key});

  @override
  State<AddTaskPage> createState() => _AddTaskPageState();
}

class _AddTaskPageState extends State<AddTaskPage> {
  final _titleController = TextEditingController();
  final _assignedToController = TextEditingController();
  final _phoneNumberController = TextEditingController();
  final _passwordController = TextEditingController();
  final _descriptionController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  late TaskManagementProvider taskProvider;

  @override
  void initState() {
    taskProvider = Provider.of<TaskManagementProvider>(context, listen: false);
    super.initState();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _assignedToController.dispose();
    _phoneNumberController.dispose();
    _passwordController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _addTaskToFirebase() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        final newTask = CardDataModel(
          title: _titleController.text,
          description: _descriptionController.text,
          assignedTo: _assignedToController.text,
          phoneNumber: _phoneNumberController.text,
          password: _passwordController.text,
        );

        // Add task to Firebase using the provider
        await taskProvider.addTask(newTask);

        if (!mounted) return;

        Navigator.of(context).pop();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Task added successfully!",
              style: TextStyle(color: Colors.white),
            ),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Error adding task: $e",
              style: const TextStyle(color: Colors.white),
            ),
            backgroundColor: Colors.red,
          ),
        );
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Task"),
        backgroundColor: Colors.purpleAccent,
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    CoreInputField(
                      controller: _titleController,
                      keyboardType: TextInputType.text,
                      maxLines: 1,
                      labelText: "Task Title",
                      validator: CustomValidators.validateTaskTitle,
                    ),
                    const SizedBox(height: 20),
                    CoreInputField(
                      controller: _assignedToController,
                      keyboardType: TextInputType.text,
                      maxLines: 1,
                      labelText: "Assigned To",
                      validator: CustomValidators.validateAssignedTo,
                    ),
                    const SizedBox(height: 20),
                    CoreInputField(
                      controller: _phoneNumberController,
                      keyboardType: TextInputType.phone,
                      maxLines: 1,
                      labelText: "Phone Number",
                      validator: CustomValidators.validatePhoneNumber,
                    ),
                    const SizedBox(height: 20),
                    PasswordInputFiled(controller: _passwordController),
                    const SizedBox(height: 40),
                    CoreInputField(
                      controller: _descriptionController,
                      keyboardType: TextInputType.multiline,
                      maxLines: 6,
                      labelText: "Task Description",
                      validator: CustomValidators.validateDescription,
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
          if (_isLoading)
            Container(
              color: Colors.black.withValues(alpha: 0.3),
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 30),
        child: ElevatedButton(
          onPressed: _isLoading ? null : _addTaskToFirebase,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.purpleAccent,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            textStyle: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          child:
              _isLoading
                  ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                  : const Text("Add Task"),
        ),
      ),
    );
  }
}
