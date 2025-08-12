require "test_helper"

class TaskTest < ActiveSupport::TestCase
  test "should create valid task" do
    task = Task.new(
      plan: plans(:ruby_plan),
      resource_unit: resource_units(:ruby_variables),
      scheduled_for: Date.current,
      duration_minutes: 30,
      state: 'pending'
    )
    assert task.valid?
    assert task.save
  end

  test "should require plan" do
    task = Task.new(
      resource_unit: resource_units(:ruby_variables),
      scheduled_for: Date.current,
      duration_minutes: 30,
      state: 'pending'
    )
    assert_not task.valid?
    assert_includes task.errors[:plan], "must exist"
  end

  test "should require scheduled_for date" do
    task = Task.new(
      plan: plans(:ruby_plan),
      resource_unit: resource_units(:ruby_variables),
      duration_minutes: 30,
      state: 'pending'
    )
    assert_not task.valid?
    assert_includes task.errors[:scheduled_for], "can't be blank"
  end

  test "should require positive duration" do
    task = Task.new(
      plan: plans(:ruby_plan),
      resource_unit: resource_units(:ruby_variables),
      scheduled_for: Date.current,
      duration_minutes: 0,
      state: 'pending'
    )
    assert_not task.valid?
    assert_includes task.errors[:duration_minutes], "must be greater than 0"
  end

  test "should validate state inclusion" do
    task = Task.new(
      plan: plans(:ruby_plan),
      resource_unit: resource_units(:ruby_variables),
      scheduled_for: Date.current,
      duration_minutes: 30
    )
    task.state = 'pending' # Valid state
    assert task.valid?
    
    # Can't set invalid state through enum
    assert_raises(ArgumentError) do
      task.state = 'invalid_state'
    end
  end

  test "should have progress events" do
    task = tasks(:completed_task)
    assert_respond_to task, :progress_events
  end

  test "today scope should return only pending tasks for today" do
    today_tasks = Task.today
    
    today_tasks.each do |task|
      assert_equal Date.current, task.scheduled_for
      assert_equal 'pending', task.state
    end
    
    # Should include pending today task
    assert_includes today_tasks, tasks(:today_task)
    
    # Should not include completed today task
    assert_not_includes today_tasks, tasks(:completed_task)
  end

  test "overdue scope should return only pending overdue tasks" do
    overdue_tasks = Task.overdue
    
    overdue_tasks.each do |task|
      assert task.scheduled_for < Date.current
      assert_equal 'pending', task.state
    end
    
    assert_includes overdue_tasks, tasks(:overdue_task)
  end

  test "upcoming scope should return future tasks" do
    upcoming_tasks = Task.upcoming
    
    upcoming_tasks.each do |task|
      assert task.scheduled_for > Date.current
    end
    
    assert_includes upcoming_tasks, tasks(:future_task)
  end

  test "should detect overdue task" do
    overdue_task = tasks(:overdue_task)
    assert overdue_task.overdue?
    
    today_task = tasks(:today_task)
    assert_not today_task.overdue?
    
    future_task = tasks(:future_task)
    assert_not future_task.overdue?
  end

  test "should detect today task" do
    today_task = tasks(:today_task)
    assert today_task.today?
    
    overdue_task = tasks(:overdue_task)
    assert_not overdue_task.today?
    
    future_task = tasks(:future_task)
    assert_not future_task.today?
  end

  test "complete! should update state and create progress event" do
    task = tasks(:today_task)
    assert_equal 'pending', task.state
    assert_equal 0, task.progress_events.count
    
    task.complete!
    
    assert_equal 'done', task.state
    assert_equal 1, task.progress_events.count
    
    progress_event = task.progress_events.last
    assert_equal 'completed_task', progress_event.event_type
    assert_equal task.duration_minutes, progress_event.minutes
    assert_equal task.plan.track, progress_event.track
  end

  test "skip! should reschedule task to next valid date" do
    task = tasks(:today_task)
    original_date = task.scheduled_for
    
    task.skip!
    
    assert task.scheduled_for > original_date
    assert_includes task.plan.weekdays_array, task.scheduled_for.wday
  end

  test "nudge! should reschedule task to tomorrow or next valid date" do
    task = tasks(:today_task)
    original_date = task.scheduled_for
    
    task.nudge!
    
    assert task.scheduled_for > original_date
    # Should be scheduled for tomorrow or later if tomorrow is not a valid weekday
    assert task.scheduled_for >= Date.current + 1.day
  end

  test "should find next valid date respecting weekdays and daily limits" do
    task = tasks(:today_task)
    
    # Test private method indirectly through skip!
    original_date = task.scheduled_for
    task.skip!
    
    new_date = task.scheduled_for
    plan = task.plan
    
    # New date should be a valid weekday for the plan
    assert_includes plan.weekdays_array, new_date.wday
    
    # New date should be in the future
    assert new_date > original_date
  end
end