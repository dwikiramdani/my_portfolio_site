import 'package:graphql/client.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  late GraphQLClient _client;

  void initialize(String graphqlEndpoint, {String? authToken}) {
    final link = authToken != null
        ? Link.concat(
            AuthLink(getToken: () => 'Bearer $authToken'),
            HttpLink(graphqlEndpoint),
          )
        : HttpLink(graphqlEndpoint);

    _client = GraphQLClient(
      cache: GraphQLCache(),
      link: link,
    );
  }

  Future<QueryResult> query(
    String query, {
    Map<String, dynamic>? variables,
  }) async {
    final options = QueryOptions(
      document: gql(query),
      variables: variables ?? {},
    );

    final result = await _client.query(options);
    if (result.hasException) {
      throw Exception(result.exception.toString());
    }
    return result;
  }

  Future<QueryResult> mutate(
    String mutation, {
    Map<String, dynamic>? variables,
  }) async {
    final options = MutationOptions(
      document: gql(mutation),
      variables: variables ?? {},
    );

    final result = await _client.mutate(options);
    if (result.hasException) {
      throw Exception(result.exception.toString());
    }
    return result;
  }
}
