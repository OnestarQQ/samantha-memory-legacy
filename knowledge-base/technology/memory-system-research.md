# 记忆系统技术研究报告

## 概览

本报告研究了先进AI记忆系统的五个核心方向，为OpenClaw设计基于文件系统的分层记忆架构提供技术方案。

---

## 1. Letta/MemGPT的三层记忆架构

### 核心原理
MemGPT借鉴操作系统的虚拟内存管理，通过Core Memory（工作内存）、Recall Memory（检索缓存）、Archival Memory（长期存储）三层架构实现超越LLM上下文窗口的记忆能力。

### 适配OpenClaw的实现方案

#### 文件结构
```
~/.openclaw/workspace/memory/
├── core/                    # Core Memory (RAM)
│   ├── persona.md          # AI角色定义
│   ├── human.md            # 用户信息
│   └── workspace.md        # 工作上下文
├── recall/                 # Recall Memory (Cache) 
│   ├── recent_facts.json   # 最近事实缓存
│   ├── session_cache.json  # 会话级缓存
│   └── hot_topics.json     # 热点主题缓存
└── archival/               # Archival Memory (Cold Storage)
    ├── conversations/      # 对话历史
    ├── documents/         # 长期文档
    └── knowledge/         # 结构化知识
```

#### 核心脚本

**memory_manager.js**
```javascript
class MemoryManager {
  constructor(workspaceRoot) {
    this.coreMemoryPath = path.join(workspaceRoot, 'memory/core');
    this.recallMemoryPath = path.join(workspaceRoot, 'memory/recall'); 
    this.archivalMemoryPath = path.join(workspaceRoot, 'memory/archival');
  }

  async loadCoreMemory() {
    // 加载核心记忆（始终在上下文中）
    const persona = await fs.readFile(path.join(this.coreMemoryPath, 'persona.md'), 'utf8');
    const human = await fs.readFile(path.join(this.coreMemoryPath, 'human.md'), 'utf8');
    return { persona, human };
  }

  async searchRecallMemory(query) {
    // 语义搜索最近事实
    const recentFacts = JSON.parse(await fs.readFile(path.join(this.recallMemoryPath, 'recent_facts.json')));
    return this.semanticSearch(query, recentFacts);
  }

  async pageInFromArchival(query, maxResults = 5) {
    // 从归档记忆中分页调入相关内容
    const results = await this.searchArchival(query, maxResults);
    // 将结果添加到recall memory作为缓存
    await this.cacheInRecall(results);
    return results;
  }
}
```

#### 所需文件
- `memory_manager.js` - 记忆管理核心逻辑
- `embedding_service.js` - 向量化服务
- `semantic_search.js` - 语义检索
- `memory_compactor.js` - 记忆压缩整理

### 预期效果
- 突破LLM上下文限制，支持无限长对话历史
- 智能记忆分层，热点信息快速访问，冷数据按需调取
- 记忆自动压缩和整理，防止冗余积累

---

## 2. Mem0的被动记忆提取

### 核心原理
Mem0通过add()方法从对话中被动提取有价值的事实信息，自动识别用户偏好、重要事件、关键决策等，并去重存储。

### 适配OpenClaw的实现方案

#### 事实提取策略
```javascript
class FactExtractor {
  async extractFacts(conversation) {
    const extractionPrompt = `
从以下对话中提取有价值的事实信息：
- 用户偏好和习惯
- 重要决策和计划  
- 关键事件和时间点
- 技术栈和工具选择
- 项目进展和状态

对话内容：
${conversation}

以JSON格式返回：
{
  "facts": [
    {"type": "preference", "content": "用户喜欢使用Vue.js", "confidence": 0.9},
    {"type": "decision", "content": "决定使用PostgreSQL作为数据库", "confidence": 0.95}
  ]
}`;
    
    return await this.llmCall(extractionPrompt);
  }

  async deduplicateFacts(newFacts, existingFacts) {
    // 语义去重逻辑
    const duplicates = [];
    for (const newFact of newFacts) {
      const embedding = await this.embed(newFact.content);
      const similarities = await this.computeSimilarities(embedding, existingFacts);
      if (similarities.some(sim => sim > 0.85)) {
        duplicates.push(newFact);
      }
    }
    return newFacts.filter(fact => !duplicates.includes(fact));
  }
}
```

#### 存储格式
**facts_database.json**
```json
{
  "facts": [
    {
      "id": "fact_001",
      "type": "preference",
      "content": "用户偏好React over Vue",
      "confidence": 0.92,
      "extracted_at": "2024-03-28T10:30:00Z",
      "conversation_id": "conv_123",
      "embedding": [0.1, 0.2, ...],
      "tags": ["frontend", "framework"]
    }
  ],
  "metadata": {
    "total_facts": 156,
    "last_extraction": "2024-03-28T10:30:00Z"
  }
}
```

#### 所需文件
- `fact_extractor.js` - 事实提取器
- `fact_deduplicator.js` - 去重逻辑
- `conversation_monitor.js` - 对话监控
- `facts_database.json` - 事实存储

### 预期效果
- 自动从对话中提取有价值信息，无需用户主动记录
- 智能去重，避免重复存储相似事实
- 持续学习用户偏好，提供更个性化的服务

---

## 3. 多策略检索（Multi-strategy Retrieval）

### 核心原理
Hindsight论文提出的四路并行检索：语义检索（向量相似度）+ BM25（关键词匹配）+ 知识图谱（实体关系）+ 时序检索（时间相关性），多策略融合提高检索准确率。

### 适配OpenClaw的实现方案

#### 并行检索架构
```javascript
class MultiStrategyRetriever {
  async search(query, options = {}) {
    const strategies = [
      this.semanticSearch(query),
      this.bm25Search(query),
      this.graphSearch(query),
      this.temporalSearch(query)
    ];
    
    const results = await Promise.all(strategies);
    return this.fuseResults(results, options.weights || [0.4, 0.3, 0.2, 0.1]);
  }

  async semanticSearch(query) {
    const queryEmbedding = await this.embed(query);
    const documents = await this.loadDocuments();
    return this.findSimilar(queryEmbedding, documents);
  }

  async bm25Search(query) {
    // TF-IDF + BM25 关键词检索
    const tokens = this.tokenize(query);
    const documents = await this.loadDocuments();
    return this.bm25Rank(tokens, documents);
  }

  async graphSearch(query) {
    // 从知识图谱中查找相关实体和关系
    const entities = await this.extractEntities(query);
    const graph = await this.loadKnowledgeGraph();
    return this.traverseGraph(entities, graph);
  }

  async temporalSearch(query) {
    // 基于时间相关性的检索
    const timeHints = this.extractTimeReferences(query);
    const documents = await this.loadDocuments();
    return this.filterByTime(documents, timeHints);
  }

  fuseResults(resultSets, weights) {
    // 加权融合多个检索结果
    const fusedScores = {};
    resultSets.forEach((results, i) => {
      results.forEach(result => {
        const id = result.id;
        fusedScores[id] = (fusedScores[id] || 0) + result.score * weights[i];
      });
    });
    return Object.entries(fusedScores)
      .sort(([,a], [,b]) => b - a)
      .slice(0, 10);
  }
}
```

#### 检索配置文件
**retrieval_config.json**
```json
{
  "strategies": {
    "semantic": {
      "weight": 0.4,
      "embedding_model": "text-embedding-3-small",
      "top_k": 20
    },
    "bm25": {
      "weight": 0.3,
      "k1": 1.5,
      "b": 0.75,
      "top_k": 15
    },
    "graph": {
      "weight": 0.2,
      "max_hops": 2,
      "min_edge_weight": 0.1
    },
    "temporal": {
      "weight": 0.1,
      "time_decay": 0.95,
      "max_age_days": 365
    }
  }
}
```

#### 所需文件
- `multi_strategy_retriever.js` - 多策略检索器
- `bm25_indexer.js` - BM25索引器
- `temporal_indexer.js` - 时序索引器
- `result_fusion.js` - 结果融合器

### 预期效果
- 检索精度显著提升，召回率和准确率双重优化
- 多维度匹配，处理不同类型的查询需求
- 自适应权重调整，根据查询类型优化策略组合

---

## 4. 知识图谱轻量实现

### 核心原理
避免重型图数据库，使用JSON文件存储实体关系，通过邻接表结构实现图遍历，支持实体提取、关系推理、路径查找等图操作。

### 适配OpenClaw的实现方案

#### 图存储格式
**knowledge_graph.json**
```json
{
  "entities": {
    "person_onestar": {
      "type": "person",
      "label": "One Star",
      "properties": {
        "role": "用户",
        "interests": ["AI", "编程"]
      }
    },
    "tech_react": {
      "type": "technology",
      "label": "React",
      "properties": {
        "category": "前端框架",
        "language": "JavaScript"
      }
    }
  },
  "relations": {
    "person_onestar -> tech_react": {
      "type": "uses",
      "weight": 0.8,
      "created_at": "2024-03-28",
      "evidence": "用户在项目中使用React"
    }
  },
  "adjacency": {
    "person_onestar": [
      {"target": "tech_react", "relation": "uses", "weight": 0.8}
    ],
    "tech_react": [
      {"target": "person_onestar", "relation": "used_by", "weight": 0.8}
    ]
  }
}
```

#### 图操作实现
```javascript
class LightweightKnowledgeGraph {
  constructor(graphPath) {
    this.graphPath = graphPath;
    this.graph = null;
  }

  async loadGraph() {
    this.graph = JSON.parse(await fs.readFile(this.graphPath, 'utf8'));
  }

  extractEntities(text) {
    // 使用NER或规则匹配提取实体
    const entities = [];
    const personRegex = /@(\w+)/g;
    const techRegex = /\b(React|Vue|Node\.js|Python)\b/g;
    
    let match;
    while ((match = personRegex.exec(text)) !== null) {
      entities.push({type: 'person', value: match[1]});
    }
    while ((match = techRegex.exec(text)) !== null) {
      entities.push({type: 'technology', value: match[1]});
    }
    
    return entities;
  }

  addEntity(id, type, label, properties = {}) {
    this.graph.entities[id] = {
      type, label, properties,
      created_at: new Date().toISOString()
    };
    if (!this.graph.adjacency[id]) {
      this.graph.adjacency[id] = [];
    }
  }

  addRelation(fromId, toId, relationType, weight = 1.0, evidence = '') {
    const relationKey = `${fromId} -> ${toId}`;
    this.graph.relations[relationKey] = {
      type: relationType,
      weight,
      evidence,
      created_at: new Date().toISOString()
    };
    
    // 更新邻接表
    this.graph.adjacency[fromId] = this.graph.adjacency[fromId] || [];
    this.graph.adjacency[fromId].push({
      target: toId,
      relation: relationType,
      weight
    });
  }

  findNeighbors(entityId, maxHops = 2) {
    const visited = new Set();
    const result = [];
    const queue = [{id: entityId, hop: 0}];
    
    while (queue.length > 0) {
      const {id, hop} = queue.shift();
      
      if (hop > maxHops || visited.has(id)) continue;
      visited.add(id);
      
      if (hop > 0) {
        result.push({
          entity: this.graph.entities[id],
          hop,
          path: [] // 可以记录路径
        });
      }
      
      const neighbors = this.graph.adjacency[id] || [];
      for (const neighbor of neighbors) {
        queue.push({id: neighbor.target, hop: hop + 1});
      }
    }
    
    return result;
  }

  async saveGraph() {
    await fs.writeFile(this.graphPath, JSON.stringify(this.graph, null, 2));
  }
}
```

#### 所需文件
- `knowledge_graph.js` - 图操作核心类
- `entity_extractor.js` - 实体提取器
- `relation_inferrer.js` - 关系推理器
- `graph_visualizer.js` - 图可视化工具

### 预期效果
- 轻量级图存储，无需额外数据库依赖
- 支持复杂实体关系查询和推理
- 可视化图结构，直观展示知识关联

---

## 5. 时序推理

### 核心原理
追踪事实的时间维度，记录事件发生时间、持续时间、变化轨迹，支持时间点查询、时间段分析、趋势预测等时序推理能力。

### 适配OpenClaw的实现方案

#### 时序数据结构
**temporal_facts.json**
```json
{
  "timeline": [
    {
      "id": "event_001",
      "timestamp": "2024-03-01T00:00:00Z",
      "type": "tech_adoption",
      "content": "开始使用Express.js",
      "entities": ["tech_express"],
      "confidence": 0.9,
      "duration": {
        "start": "2024-03-01",
        "end": "2024-03-15"
      }
    },
    {
      "id": "event_002", 
      "timestamp": "2024-03-15T00:00:00Z",
      "type": "tech_migration",
      "content": "从Express迁移到Fastify",
      "entities": ["tech_express", "tech_fastify"],
      "confidence": 0.95,
      "relations": [
        {"type": "replaces", "from": "tech_express", "to": "tech_fastify"}
      ]
    }
  ],
  "indices": {
    "by_time": {
      "2024-03": ["event_001", "event_002"]
    },
    "by_entity": {
      "tech_express": ["event_001", "event_002"]
    }
  }
}
```

#### 时序查询实现
```javascript
class TemporalReasoner {
  constructor(timelinePath) {
    this.timelinePath = timelinePath;
    this.timeline = null;
  }

  async loadTimeline() {
    this.timeline = JSON.parse(await fs.readFile(this.timelinePath, 'utf8'));
  }

  addEvent(event) {
    event.id = event.id || `event_${Date.now()}`;
    event.timestamp = event.timestamp || new Date().toISOString();
    
    this.timeline.timeline.push(event);
    this.updateIndices(event);
    return event.id;
  }

  queryTimeRange(startTime, endTime) {
    return this.timeline.timeline.filter(event => {
      const eventTime = new Date(event.timestamp);
      return eventTime >= new Date(startTime) && eventTime <= new Date(endTime);
    });
  }

  queryEntityHistory(entityId) {
    return this.timeline.timeline
      .filter(event => event.entities && event.entities.includes(entityId))
      .sort((a, b) => new Date(a.timestamp) - new Date(b.timestamp));
  }

  analyzeEntityEvolution(entityId) {
    const history = this.queryEntityHistory(entityId);
    const evolution = {
      entity: entityId,
      lifecycle_events: [],
      state_changes: [],
      relationships_timeline: []
    };

    for (const event of history) {
      if (event.type === 'creation') {
        evolution.lifecycle_events.push({type: 'created', time: event.timestamp});
      } else if (event.type === 'modification') {
        evolution.state_changes.push({
          time: event.timestamp,
          change: event.content
        });
      }
      
      if (event.relations) {
        evolution.relationships_timeline.push({
          time: event.timestamp,
          relations: event.relations
        });
      }
    }

    return evolution;
  }

  detectPatterns(entityId, timeWindow = 30) {
    const history = this.queryEntityHistory(entityId);
    const patterns = {
      usage_frequency: {},
      migration_patterns: [],
      adoption_patterns: []
    };

    // 检测使用频率模式
    const windowStart = new Date();
    windowStart.setDate(windowStart.getDate() - timeWindow);
    
    const recentEvents = history.filter(
      event => new Date(event.timestamp) >= windowStart
    );

    patterns.usage_frequency = {
      total_mentions: recentEvents.length,
      frequency: recentEvents.length / timeWindow,
      trend: this.calculateTrend(recentEvents)
    };

    return patterns;
  }

  calculateTrend(events) {
    if (events.length < 2) return 'stable';
    
    const timePoints = events.map(e => new Date(e.timestamp).getTime());
    const intervals = timePoints.slice(1).map((t, i) => t - timePoints[i]);
    const avgInterval = intervals.reduce((a, b) => a + b, 0) / intervals.length;
    
    if (avgInterval < 7 * 24 * 60 * 60 * 1000) return 'increasing';
    if (avgInterval > 30 * 24 * 60 * 60 * 1000) return 'decreasing';
    return 'stable';
  }
}
```

#### 时序可视化配置
**temporal_config.json**
```json
{
  "visualization": {
    "timeline_granularity": "day",
    "max_events_per_view": 50,
    "color_coding": {
      "creation": "#4CAF50",
      "modification": "#2196F3", 
      "deletion": "#F44336",
      "migration": "#FF9800"
    }
  },
  "analysis": {
    "pattern_detection_window": 30,
    "trend_sensitivity": 0.1,
    "relationship_weight_threshold": 0.3
  }
}
```

#### 所需文件
- `temporal_reasoner.js` - 时序推理器
- `timeline_manager.js` - 时间线管理器
- `pattern_detector.js` - 模式检测器
- `temporal_visualizer.js` - 时序可视化

### 预期效果
- 精确追踪技术栈和工具的演进历程
- 自动检测使用模式和迁移趋势  
- 基于历史数据预测未来技术选择

---

## 集成方案

### 统一记忆API
```javascript
class IntegratedMemorySystem {
  constructor(workspaceRoot) {
    this.memoryManager = new MemoryManager(workspaceRoot);
    this.factExtractor = new FactExtractor();
    this.multiRetriever = new MultiStrategyRetriever();
    this.knowledgeGraph = new LightweightKnowledgeGraph();
    this.temporalReasoner = new TemporalReasoner();
  }

  async processConversation(conversation) {
    // 1. 提取事实
    const facts = await this.factExtractor.extractFacts(conversation);
    
    // 2. 更新知识图谱
    const entities = this.knowledgeGraph.extractEntities(conversation);
    for (const entity of entities) {
      await this.knowledgeGraph.addEntity(entity.id, entity.type, entity.label);
    }
    
    // 3. 添加时序事件
    for (const fact of facts) {
      await this.temporalReasoner.addEvent({
        type: fact.type,
        content: fact.content,
        entities: fact.entities
      });
    }
    
    // 4. 更新记忆分层
    await this.memoryManager.updateRecallMemory(facts);
  }

  async query(question) {
    // 统一检索入口
    const results = await this.multiRetriever.search(question);
    
    // 添加图谱和时序增强
    const graphResults = await this.knowledgeGraph.findNeighbors(question);
    const temporalResults = await this.temporalReasoner.queryRelated(question);
    
    return this.fusionResults([results, graphResults, temporalResults]);
  }
}
```

### 部署结构
```
memory_system/
├── core/
│   ├── memory_manager.js
│   ├── fact_extractor.js
│   ├── multi_strategy_retriever.js
│   ├── knowledge_graph.js
│   └── temporal_reasoner.js
├── data/
│   ├── memory/
│   ├── knowledge_graph.json
│   └── temporal_facts.json
├── config/
│   ├── retrieval_config.json
│   └── temporal_config.json
└── utils/
    ├── embedding_service.js
    ├── nlp_utils.js
    └── visualization_tools.js
```

## 预期总体效果

1. **智能记忆分层**: 热点信息快速访问，历史数据按需调取
2. **自动知识提取**: 从对话中被动学习，持续完善知识库  
3. **多维精准检索**: 语义+关键词+图谱+时序四路并行
4. **轻量图谱支持**: 无需重型数据库的实体关系推理
5. **时序演进追踪**: 技术栈变化和项目演进的时间维度分析

该方案为OpenClaw提供了完整的高级记忆能力，支持长期对话记忆、智能知识管理、多策略信息检索等核心功能。