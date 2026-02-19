import { NextRequest, NextResponse } from 'next/server';
import { createServerSupabaseClient } from '@/lib/supabase';
import { classifyContent } from '@/lib/openai';

export async function POST(request: NextRequest) {
  try {
    const { content } = await request.json();

    if (!content || typeof content !== 'string') {
      return NextResponse.json(
        { error: 'Content is required' },
        { status: 400 }
      );
    }

    // Step 1: Classify content using AI
    const classification = await classifyContent(content);

    // Step 2: Store in Supabase based on classification
    const serverSupabase = createServerSupabaseClient();
    
    let result;
    
    if (classification.type === 'todo') {
      const { data, error } = await serverSupabase
        .from('todos')
        .insert({
          content: classification.content,
          tags: classification.tags,
          due_date: classification.dueDate || null,
        })
        .select()
        .single();
      
      if (error) throw new Error(error.message);
      result = { type: 'todo', data };
    } else {
      const { data, error } = await serverSupabase
        .from('notes')
        .insert({
          content: classification.content,
          tags: classification.tags,
        })
        .select()
        .single();
      
      if (error) throw new Error(error.message);
      result = { type: 'note', data };
    }

    return NextResponse.json({
      success: true,
      classification,
      result,
    });
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Unknown error';
    return NextResponse.json(
      { error: `Failed to classify content: ${message}` },
      { status: 500 }
    );
  }
}

export async function GET() {
  return NextResponse.json({ message: 'Use POST to classify content' });
}
