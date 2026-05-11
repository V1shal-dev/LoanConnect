import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/models/contact_model.dart';
import '../../data/repositories/contact_repository.dart';

// Events
abstract class ContactEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadAllContacts extends ContactEvent {}

class LoadEmployeeContacts extends ContactEvent {
  final String employeeId;

  LoadEmployeeContacts({required this.employeeId});

  @override
  List<Object?> get props => [employeeId];
}

class LoadUnassignedContacts extends ContactEvent {}

class AddContact extends ContactEvent {
  final ContactModel contact;

  AddContact({required this.contact});

  @override
  List<Object?> get props => [contact];
}

class UpdateContact extends ContactEvent {
  final String contactId;
  final Map<String, dynamic> data;

  UpdateContact({required this.contactId, required this.data});

  @override
  List<Object?> get props => [contactId, data];
}

class AssignContact extends ContactEvent {
  final String contactId;
  final String employeeId;
  final String employeeName;

  AssignContact({
    required this.contactId,
    required this.employeeId,
    required this.employeeName,
  });

  @override
  List<Object?> get props => [contactId, employeeId, employeeName];
}

class DeleteContact extends ContactEvent {
  final String contactId;

  DeleteContact({required this.contactId});

  @override
  List<Object?> get props => [contactId];
}

class SearchContacts extends ContactEvent {
  final String query;

  SearchContacts({required this.query});

  @override
  List<Object?> get props => [query];
}

class FilterContactsByStatus extends ContactEvent {
  final String status;

  FilterContactsByStatus({required this.status});

  @override
  List<Object?> get props => [status];
}

// States
abstract class ContactState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ContactInitial extends ContactState {}

class ContactLoading extends ContactState {}

class ContactLoaded extends ContactState {
  final List<ContactModel> contacts;

  ContactLoaded({required this.contacts});

  @override
  List<Object?> get props => [contacts];
}

class ContactError extends ContactState {
  final String message;

  ContactError({required this.message});

  @override
  List<Object?> get props => [message];
}

class ContactAdded extends ContactState {
  final String contactId;

  ContactAdded({required this.contactId});

  @override
  List<Object?> get props => [contactId];
}

class ContactUpdated extends ContactState {}

class ContactDeleted extends ContactState {}

class ContactAssigned extends ContactState {}

// Bloc
class ContactBloc extends Bloc<ContactEvent, ContactState> {
  final ContactRepository contactRepository;

  ContactBloc({required this.contactRepository}) : super(ContactInitial()) {
    on<LoadAllContacts>(_onLoadAllContacts);
    on<LoadEmployeeContacts>(_onLoadEmployeeContacts);
    on<LoadUnassignedContacts>(_onLoadUnassignedContacts);
    on<AddContact>(_onAddContact);
    on<UpdateContact>(_onUpdateContact);
    on<AssignContact>(_onAssignContact);
    on<DeleteContact>(_onDeleteContact);
    on<SearchContacts>(_onSearchContacts);
    on<FilterContactsByStatus>(_onFilterContactsByStatus);
  }

  Future<void> _onLoadAllContacts(
      LoadAllContacts event,
      Emitter<ContactState> emit,
      ) async {
    emit(ContactLoading());
    try {
      final contacts = await contactRepository.getAllContacts();
      emit(ContactLoaded(contacts: contacts));
    } catch (e) {
      emit(ContactError(message: e.toString()));
    }
  }

  Future<void> _onLoadEmployeeContacts(
      LoadEmployeeContacts event,
      Emitter<ContactState> emit,
      ) async {
    emit(ContactLoading());
    try {
      final contacts = await contactRepository.getContactsByEmployee(event.employeeId);
      emit(ContactLoaded(contacts: contacts));
    } catch (e) {
      emit(ContactError(message: e.toString()));
    }
  }

  Future<void> _onLoadUnassignedContacts(
      LoadUnassignedContacts event,
      Emitter<ContactState> emit,
      ) async {
    emit(ContactLoading());
    try {
      final contacts = await contactRepository.getUnassignedContacts();
      emit(ContactLoaded(contacts: contacts));
    } catch (e) {
      emit(ContactError(message: e.toString()));
    }
  }

  Future<void> _onAddContact(
      AddContact event,
      Emitter<ContactState> emit,
      ) async {
    emit(ContactLoading());
    try {
      final contactId = await contactRepository.addContact(event.contact);
      emit(ContactAdded(contactId: contactId));
    } catch (e) {
      emit(ContactError(message: e.toString()));
    }
  }

  Future<void> _onUpdateContact(
      UpdateContact event,
      Emitter<ContactState> emit,
      ) async {
    emit(ContactLoading());
    try {
      await contactRepository.updateContact(event.contactId, event.data);
      emit(ContactUpdated());
    } catch (e) {
      emit(ContactError(message: e.toString()));
    }
  }

  Future<void> _onAssignContact(
      AssignContact event,
      Emitter<ContactState> emit,
      ) async {
    emit(ContactLoading());
    try {
      await contactRepository.assignContact(
        event.contactId,
        event.employeeId,
        event.employeeName,
      );
      emit(ContactAssigned());
    } catch (e) {
      emit(ContactError(message: e.toString()));
    }
  }

  Future<void> _onDeleteContact(
      DeleteContact event,
      Emitter<ContactState> emit,
      ) async {
    emit(ContactLoading());
    try {
      await contactRepository.deleteContact(event.contactId);
      emit(ContactDeleted());
    } catch (e) {
      emit(ContactError(message: e.toString()));
    }
  }

  Future<void> _onSearchContacts(
      SearchContacts event,
      Emitter<ContactState> emit,
      ) async {
    emit(ContactLoading());
    try {
      final contacts = await contactRepository.searchContacts(event.query);
      emit(ContactLoaded(contacts: contacts));
    } catch (e) {
      emit(ContactError(message: e.toString()));
    }
  }

  Future<void> _onFilterContactsByStatus(
      FilterContactsByStatus event,
      Emitter<ContactState> emit,
      ) async {
    emit(ContactLoading());
    try {
      final contacts = await contactRepository.getContactsByStatus(event.status);
      emit(ContactLoaded(contacts: contacts));
    } catch (e) {
      emit(ContactError(message: e.toString()));
    }
  }
}