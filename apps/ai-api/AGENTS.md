# AI API Service - Agent Context Guide

## Overview

The AI API service is the core RAG (Retrieval-Augmented Generation) engine of NotSoFAQs. Built with FastAPI and Python, it handles document ingestion, vector storage, semantic search, and AI-powered response generation.

## Architecture

### Core Components

```
src/
├── api/                    # FastAPI routers and schemas
│   ├── routers/
│   │   ├── ingest.py      # Document ingestion endpoints
│   │   └── query.py       # Chat query endpoints
│   └── schemas.py         # Pydantic models
├── core/                  # Configuration and settings
│   └── config.py         # Environment configuration
├── ingest/               # Document processing
│   ├── indexer.py        # Vector database operations
│   └── loaders.py        # Document loaders (URL, PDF, Markdown)
├── rag/                  # RAG pipeline components
│   ├── chunking.py       # Text chunking strategies
│   ├── embeddings.py     # Vector embeddings
│   ├── generate.py       # LLM response generation
│   ├── pipeline.py       # Main RAG pipeline
│   └── retriever.py      # Document retrieval
├── store/                # Vector database interface
│   └── qdrant.py         # Qdrant client and operations
└── utils/                # Utility functions
```

## Key Features

### Document Ingestion
- **URL Processing**: Web scraping and content extraction
- **PDF Processing**: PDF text extraction and parsing
- **Markdown Processing**: Direct markdown content ingestion
- **Text Chunking**: Intelligent text splitting for optimal retrieval
- **Vector Embeddings**: OpenAI embeddings for semantic search

### RAG Pipeline
- **Semantic Search**: Vector similarity search in Qdrant
- **Context Building**: Relevant document retrieval and context assembly
- **Response Generation**: GPT-4 powered answer generation with citations
- **Confidence Scoring**: Response confidence estimation

### Multi-Tenant Support
- **Collection Isolation**: Separate Qdrant collections per tenant
- **Tenant-Specific Processing**: All operations scoped to tenant_id
- **Data Segregation**: Complete tenant data isolation

## API Endpoints

### Health Check
```
GET /health
```
Returns service status and Qdrant connectivity.

### Document Ingestion
```
POST /ingest
```
Accepts array of ingestion items:
```json
[
  {
    "tenant_id": "demo",
    "type": "url",
    "data": "https://example.com/faq"
  }
]
```

### Chat Query
```
POST /query
```
Accepts query request:
```json
{
  "tenant_id": "demo",
  "question": "How do I reset my password?"
}
```

Returns response with answer, citations, and confidence:
```json
{
  "answer_html": "<p>To reset your password...</p>",
  "citations": [
    {
      "id": 1,
      "url": "https://example.com/faq",
      "snippet": "Password reset instructions..."
    }
  ],
  "confidence": 0.85
}
```

## Configuration

### Environment Variables
- `OPENAI_API_KEY`: OpenAI API key for embeddings and generation
- `QDRANT_URL`: Qdrant vector database URL (default: `http://qdrant:6333`)
- `COLLECTION_PREFIX`: Prefix for Qdrant collections (default: `notsofaq_`)

### Dependencies
- **FastAPI**: Web framework
- **LangChain**: LLM framework and document processing
- **Qdrant**: Vector database client
- **OpenAI**: Embeddings and text generation
- **Poetry**: Dependency management

## RAG Pipeline Details

### Document Processing Flow
1. **Ingestion**: Document loaded via appropriate loader
2. **Chunking**: Text split into optimal chunks (500-1000 chars)
3. **Embedding**: Chunks converted to vector embeddings
4. **Storage**: Vectors stored in Qdrant with metadata

### Query Processing Flow
1. **Query Embedding**: User question converted to vector
2. **Retrieval**: Similar documents retrieved from Qdrant
3. **Context Building**: Retrieved documents assembled into context
4. **Generation**: LLM generates response with citations
5. **Response**: Formatted response returned to client

### Chunking Strategy
- **Recursive Character Splitter**: LangChain's recursive splitter
- **Chunk Size**: 1000 characters with 200 character overlap
- **Metadata Preservation**: Source URL, tenant_id, chunk index

### Embedding Model
- **Model**: OpenAI `text-embedding-3-small`
- **Dimensions**: 1536 dimensions
- **Usage**: Both document chunks and user queries

### LLM Configuration
- **Model**: GPT-4o-mini
- **Temperature**: 0 (deterministic responses)
- **Context Window**: Optimized for retrieved document context
- **Prompt Engineering**: Structured prompts for consistent responses

## Vector Database (Qdrant)

### Collection Structure
- **Naming**: `{COLLECTION_PREFIX}{tenant_id}`
- **Vector Size**: 1536 dimensions (OpenAI embeddings)
- **Distance Metric**: Cosine similarity
- **Payload**: Document metadata (URL, chunk_index, content)

### Operations
- **Collection Creation**: Automatic collection creation per tenant
- **Document Upsert**: Batch upsert operations for efficiency
- **Similarity Search**: K-nearest neighbor search
- **Metadata Filtering**: Tenant-scoped queries

## Error Handling

### Common Error Scenarios
1. **Missing Collection**: Tenant has no indexed documents
2. **Empty Retrieval**: No relevant documents found
3. **API Failures**: OpenAI or Qdrant service issues
4. **Invalid Input**: Malformed requests or unsupported formats

### Error Responses
- **Graceful Degradation**: Fallback responses when possible
- **Detailed Error Messages**: Helpful error information
- **Logging**: Comprehensive error logging for debugging

## Performance Considerations

### Optimization Strategies
- **Batch Processing**: Efficient document ingestion
- **Vector Caching**: Embedding reuse where possible
- **Connection Pooling**: Qdrant client connection management
- **Async Operations**: Non-blocking API operations

### Monitoring
- **Response Times**: API endpoint performance tracking
- **Embedding Usage**: OpenAI API usage monitoring
- **Vector Storage**: Qdrant storage and query performance
- **Error Rates**: Service reliability metrics

## Development

### Local Development
```bash
# Install dependencies
poetry install

# Start Qdrant locally
docker run -p 6333:6333 qdrant/qdrant:latest

# Run API server
poetry run uvicorn src.main:app --reload --host 0.0.0.0 --port 8000
```

### Testing
```bash
# Run tests (when available)
poetry run pytest

# Test specific endpoint
curl -X POST http://localhost:8000/query \
  -H "Content-Type: application/json" \
  -d '{"tenant_id": "demo", "question": "test question"}'
```

### Code Quality
```bash
# Format code
poetry run black src/
poetry run isort src/

# Type checking
poetry run mypy src/
```

## Integration Points

### Rails API Integration
- **Proxy Endpoints**: Rails forwards requests to AI API
- **Tenant Context**: Tenant_id passed through all requests
- **Error Handling**: Consistent error responses
- **Authentication**: API key validation at Rails level

### Frontend Integration
- **Response Format**: HTML responses for direct display
- **Citation Support**: Structured citation data
- **Error States**: Graceful error handling in UI
- **Loading States**: Async operation support

## Security Considerations

### Data Protection
- **Tenant Isolation**: Complete data segregation
- **API Key Security**: Secure OpenAI API key management
- **Input Validation**: Request validation and sanitization
- **Rate Limiting**: API usage limits (implemented at Rails level)

### Privacy
- **Data Retention**: Configurable data retention policies
- **Audit Logging**: Request and response logging
- **Access Control**: Tenant-scoped access only

## Troubleshooting

### Common Issues
1. **Qdrant Connection**: Check Qdrant service status
2. **OpenAI API**: Verify API key and usage limits
3. **Collection Missing**: Ensure tenant has ingested documents
4. **Memory Issues**: Monitor embedding and vector storage usage

### Debug Commands
```bash
# Check Qdrant health
curl http://localhost:6333/healthz

# List collections
curl http://localhost:6333/collections

# Check specific collection
curl http://localhost:6333/collections/notsofaq_demo
```

### Log Analysis
- **Request Logging**: All API requests logged
- **Error Tracking**: Detailed error information
- **Performance Metrics**: Response time tracking
- **Usage Statistics**: API usage patterns

## Future Enhancements

### Planned Features
- **Advanced Chunking**: Semantic chunking strategies
- **Multi-Modal Support**: Image and document processing
- **Custom Models**: Fine-tuned models per tenant
- **Advanced Retrieval**: Hybrid search (semantic + keyword)

### Technical Improvements
- **Caching Layer**: Redis for response caching
- **Streaming Responses**: Real-time response streaming
- **Batch Processing**: Async document processing
- **Monitoring**: Advanced metrics and alerting

---

*This document provides comprehensive context for AI agents working on the AI API service. For project-wide context, refer to the root AGENTS.md file.*
