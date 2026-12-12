import 'package:http/http.dart' as http;

import 'http/http_client.dart';
import 'resources/agents.dart';
import 'resources/appointments.dart';
import 'resources/calls.dart';
import 'resources/campaigns.dart';
import 'resources/channels.dart';
import 'resources/contacts.dart';
import 'resources/conversations.dart';
import 'resources/departments.dart';
import 'resources/emails.dart';
import 'resources/labels.dart';
import 'resources/messages.dart';
import 'resources/oauth.dart';
import 'resources/templates.dart';
import 'resources/whatsapp_templates.dart';

class OmniderClient {
  OmniderClient({
    required this.apiKey,
    String baseUri = defaultBaseUri,
    Duration timeout = const Duration(seconds: 30),
    http.Client? httpClient,
  }) : baseUri = baseUri.replaceAll(RegExp(r'/$'), '') {
    _http = HttpClient(
      baseUri: this.baseUri,
      apiKey: apiKey,
      timeout: timeout,
      client: httpClient,
    );
    contacts = Contacts(_http);
    oauth = OAuth(_http);
    labels = Labels(_http);
    departments = Departments(_http);
    agents = Agents(_http);
    templates = Templates(_http);
    whatsappTemplates = WhatsappTemplates(_http);
    campaigns = Campaigns(_http);
    channels = Channels(_http);
    appointments = Appointments(_http);
    calls = Calls(_http);
    messages = Messages(_http);
    emails = Emails(_http);
    conversations = Conversations(_http);
  }

  static const String defaultBaseUri = 'https://rest.omnider.com';

  final String apiKey;
  final String baseUri;
  late final HttpClient _http;
  late final Contacts contacts;
  late final OAuth oauth;
  late final Labels labels;
  late final Departments departments;
  late final Agents agents;
  late final Templates templates;
  late final WhatsappTemplates whatsappTemplates;
  late final Campaigns campaigns;
  late final Channels channels;
  late final Appointments appointments;
  late final Calls calls;
  late final Messages messages;
  late final Emails emails;
  late final Conversations conversations;

  void close() => _http.close();
}
