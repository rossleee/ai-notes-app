const apiKey = process.env.OPENAI_API_KEY || '';
const baseUrl = process.env.OPENAI_BASE_URL || 'https://api.openai.com/v1';

console.log('OpenAI Config:', {
  hasApiKey: !!apiKey,
  baseUrl,
});

export interface ClassificationResult {
  type: 'note' | 'todo';
  content: string;
  tags: string[];
  dueDate?: string;
}

export async function classifyContent(userInput: string): Promise<ClassificationResult> {
  const systemPrompt = `你是一个智能分类助手。用户会输入一段内容，你需要判断它应该存入：
1. 记事本（note）- 一般性的记录、想法、笔记等
2. 待办（todo）- 需要完成的任务、有截止日期的事项

请以JSON格式返回，格式如下：
{
  "type": "note" 或 "todo",
  "content": "整理后的内容",
  "tags": ["标签1", "标签2"],
  "dueDate": "YYYY-MM-DD" (仅当type为todo且用户提到日期时)
}

规则：
- 如果内容提到"明天"、"下周一"、"3天后"等日期，转换为具体日期
- 如果没有提到日期，dueDate可以为空
- 标签应该是从内容中提取的关键主题
- 只返回JSON，不要有其他文字`;

  const response = await fetch(`${baseUrl}/chat/completions`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${apiKey}`,
    },
    body: JSON.stringify({
      model: 'gpt-4o',
      messages: [
        { role: 'system', content: systemPrompt },
        { role: 'user', content: userInput },
      ],
      temperature: 0.3,
    }),
  });

  if (!response.ok) {
    const errorText = await response.text();
    console.error('OpenAI API Error:', response.status, errorText);
    throw new Error(`Failed to classify content: ${response.status}`);
  }

  const data = await response.json();
  let result = data.choices[0]?.message?.content;
  
  if (!result) {
    throw new Error('Failed to classify content');
  }

  // 清理 markdown 代码块
  result = result.replace(/```json\s*/, '').replace(/```\s*/, '').trim();

  return JSON.parse(result) as ClassificationResult;
}
