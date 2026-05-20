import { HttpRequest, InvocationContext } from '@azure/functions';
import { httpTriggerDemo } from '../httpTriggerDemo';

describe('httpTriggerDemo', () => {
  let context: InvocationContext;
  
  beforeEach(() => {
    context = {
      log: jest.fn(),
      functionName: 'httpTriggerDemo',
      invocationId: 'test-id',
      traceContext: {},
      options: {},
      extraInputs: [],
      extraOutputs: [],
    } as unknown as InvocationContext;
  });

  it('should return "Hello, world!" when no name is provided', async () => {
    const request = {
      url: 'http://localhost:7071/api/httpTriggerDemo',
      method: 'GET',
      query: new URLSearchParams(),
      params: {},
      text: jest.fn().mockResolvedValue(''),
    } as unknown as HttpRequest;

    const response = await httpTriggerDemo(request, context);
    expect(response.body).toBe('Hello, world!');
  });

  it('should return personalized greeting when name is provided in query', async () => {
    const request = {
      url: 'http://localhost:7071/api/httpTriggerDemo?name=Test',
      method: 'GET',
      query: new URLSearchParams('name=Test'),
      params: {},
      text: jest.fn().mockResolvedValue(''),
    } as unknown as HttpRequest;

    const response = await httpTriggerDemo(request, context);
    expect(response.body).toBe('Hello, Test!');
  });

  it('should return personalized greeting when name is provided in body', async () => {
    const request = {
      url: 'http://localhost:7071/api/httpTriggerDemo',
      method: 'POST',
      query: new URLSearchParams(),
      params: {},
      text: jest.fn().mockResolvedValue('Test'),
    } as unknown as HttpRequest;

    const response = await httpTriggerDemo(request, context);
    expect(response.body).toBe('Hello, Test!');
  });
});