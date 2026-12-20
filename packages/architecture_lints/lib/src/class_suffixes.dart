const widgetSuffixes = {
  'Widget',
  'Component',
  'Page',
  'View',
  'Tile',
  'Button',
  'Field',
  'Dialog',
  'Menu',
  'Card',
  'Bar',
  'Builder',
};

const abstractSuffixes = {
  'Datasource',
  'Repository',
  'Factory',
  'Usecase',
  'Format',
};

const immutableSuffixes = {
  'Entity',
  'Record',
  'Model',
  'Params',
  'State',
  'Event',
  'Failure',
  'Exception',
  'Controller',
  'Repository',
  'RepositoryImpl',
  'Factory',
  'FactoryImpl',
  'Datasource',
  'Route',
  'RouteConfig',
  'Navigator',
  'Dependencies',
  'Format',
  'Reader',
  'Listener',
  'Interceptor',
  'Layout',
  'Painter',
  'Colors',
  'Settings',
  'Synthesizer',
};

/// What holds state and nothing else is a `Store`. The others do a job that
/// needs state, as playing notes does.
const mutableSuffixes = {'Store', 'Player', 'Channel', 'Bus', 'Routes'};
