# Show how many tasks are complete
class Progress
  def initialize(tasks)
    @tasks = tasks
  end

  def summary
    done = @tasks.count(:done)
    "#{done} / #{@tasks.size}"
  end
end

puts Progress.new([:done, :open, :done]).summary
