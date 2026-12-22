import { createServer } from 'node:http';
import { createYoga } from 'graphql-yoga';
import { schema } from './schema.js';

const yoga = createYoga({
  schema,
  graphqlEndpoint: '/api/graphql',
  logging: 'warn', // Cloud Run already logs every request
  graphiql: {
    defaultQuery: `# Welcome to GraphiQL

{
  fish {
    name
    picture
    description
  }
}
`,
  },
});

const server = createServer((req, res) => {
  // api.graphql.fish serves the same API at /graphql and /graphiql.
  if (/^\/graph(i)?ql(\/|\?|$)/.test(req.url)) req.url = '/api' + req.url;
  // /api/graphiql serves GraphiQL (yoga renders it for HTML GETs to its endpoint); its queries POST back here.
  if (req.url.split('?')[0] === '/api/graphiql') {
    req.url = req.url.replace('/api/graphiql', '/api/graphql');
    if (req.method === 'GET') req.headers.accept = 'text/html';
  }
  yoga(req, res);
});

const port = process.env.PORT || 4000;
server.listen(port, () => console.log(`http://localhost:${port}/api/graphiql`));
process.on('SIGTERM', () => server.close());
