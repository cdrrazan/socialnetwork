# Tasks for checking and repairing data, e.g. before or after the 2026
# schema upgrade. Both delegate to DataAudit.
namespace :data do
  # Prints DataAudit#report and exits with status 1 when problems are found,
  # so it can gate CI or a deploy script.
  desc "Report rows that break the app's data rules (exits with status 1 if any are found)"
  task audit: :environment do
    audit = DataAudit.new
    puts audit.report
    exit 1 unless audit.clean?
  end

  # Runs DataAudit.reset_counters! and prints how many posts and questions
  # were processed. Fixes the counter_drift problems data:audit reports.
  desc "Recalculate comment, answer and vote counter caches"
  task reset_counters: :environment do
    updated = DataAudit.reset_counters!
    puts "Reset counters on #{updated} record(s)."
  end
end
