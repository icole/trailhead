require "test_helper"

class ProgressEventTest < ActiveSupport::TestCase
  test "should create valid progress event" do
    progress_event = ProgressEvent.new(
      track: tracks(:ruby_track),
      event_type: 'completed_task',
      minutes: 30,
      completed_at: Time.current
    )
    assert progress_event.valid?
    assert progress_event.save
  end

  test "should require track" do
    progress_event = ProgressEvent.new(
      event_type: 'completed_task',
      minutes: 30,
      completed_at: Time.current
    )
    assert_not progress_event.valid?
    assert_includes progress_event.errors[:track], "must exist"
  end

  test "should require event_type" do
    progress_event = ProgressEvent.new(
      track: tracks(:ruby_track),
      minutes: 30,
      completed_at: Time.current
    )
    assert_not progress_event.valid?
    assert_includes progress_event.errors[:event_type], "can't be blank"
  end

  test "should require positive minutes" do
    progress_event = ProgressEvent.new(
      track: tracks(:ruby_track),
      event_type: 'completed_task',
      minutes: 0,
      completed_at: Time.current
    )
    assert_not progress_event.valid?
    assert_includes progress_event.errors[:minutes], "must be greater than 0"
  end

  test "should require completed_at timestamp" do
    progress_event = ProgressEvent.new(
      track: tracks(:ruby_track),
      event_type: 'completed_task',
      minutes: 30
    )
    assert_not progress_event.valid?
    assert_includes progress_event.errors[:completed_at], "can't be blank"
  end

  test "should belong to track" do
    progress_event = progress_events(:completed_ruby_variables)
    assert_equal tracks(:ruby_track), progress_event.track
  end

  test "should allow optional task association" do
    # Test with task
    task = tasks(:completed_task)
    progress_event = ProgressEvent.create!(
      track: task.plan.track,
      task: task,
      event_type: 'completed_task',
      minutes: task.duration_minutes,
      completed_at: Time.current
    )
    assert_equal task, progress_event.task
    
    # Test without task (custom progress)
    progress_event = ProgressEvent.create!(
      track: tracks(:ruby_track),
      event_type: 'manual_entry',
      minutes: 15,
      completed_at: Time.current
    )
    assert_nil progress_event.task
  end

  test "should validate completed_at is not in future" do
    progress_event = ProgressEvent.new(
      track: tracks(:ruby_track),
      event_type: 'completed_task',
      minutes: 30,
      completed_at: 1.day.from_now
    )
    assert_not progress_event.valid?
    assert_includes progress_event.errors[:completed_at], "can't be in the future"
  end

  test "should scope by date range" do
    today_start = Time.current.beginning_of_day
    today_end = Time.current.end_of_day
    
    today_events = ProgressEvent.where(completed_at: today_start..today_end)
    
    # Should include events from today
    assert_includes today_events, progress_events(:completed_ruby_variables)
    assert_includes today_events, progress_events(:completed_rails_mvc)
    
    # Should not include events from yesterday
    assert_not_includes today_events, progress_events(:yesterday_progress)
  end

  test "should sum minutes for progress tracking" do
    ruby_track = tracks(:ruby_track)
    
    # Create progress events for testing
    ProgressEvent.create!(
      track: ruby_track,
      event_type: 'completed_task',
      minutes: 30,
      completed_at: Time.current
    )
    
    ProgressEvent.create!(
      track: ruby_track,
      event_type: 'completed_task',
      minutes: 45,
      completed_at: Time.current
    )
    
    today_minutes = ruby_track.progress_events
                              .where(completed_at: Time.current.beginning_of_day..Time.current.end_of_day)
                              .sum(:minutes)
    
    assert today_minutes >= 75 # At least our test events plus any from fixtures
  end
end