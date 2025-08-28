import { NextResponse } from 'next/server'
import { createClient } from '@/lib/supabase/server'

export async function GET() {
  try {
    const supabase = await createClient()
    
    // Test authentication
    const { data: { user }, error: authError } = await supabase.auth.getUser()
    
    if (authError) {
      return NextResponse.json({ 
        error: 'Auth error', 
        details: authError.message 
      }, { status: 401 })
    }
    
    if (!user) {
      return NextResponse.json({ 
        error: 'No authenticated user' 
      }, { status: 401 })
    }
    
    // Test database connection
    const { data: questions, error: dbError } = await supabase
      .from('questions')
      .select('id, question_text')
      .limit(1)
    
    if (dbError) {
      return NextResponse.json({ 
        error: 'Database error', 
        details: dbError.message 
      }, { status: 500 })
    }
    
    return NextResponse.json({
      success: true,
      user: {
        id: user.id,
        email: user.email
      },
      questionCount: questions?.length || 0,
      sampleQuestion: questions?.[0]
    })
    
  } catch (error) {
    return NextResponse.json({ 
      error: 'Server error', 
      details: error instanceof Error ? error.message : 'Unknown error'
    }, { status: 500 })
  }
}
