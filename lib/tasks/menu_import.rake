# frozen_string_literal: true

namespace :menu do
  desc "Import restaurants, menus, and menu items from a JSON file"
  task :import, [ :file_path ] => :environment do |_t, args|
    file_path = args[:file_path]

    if file_path.blank?
      puts "Usage: bin/rails menu:import[path/to/file.json]"
      exit 1
    end

    unless File.exist?(file_path)
      puts "Error: File not found — #{file_path}"
      exit 1
    end

    json_string = JSON.parse(File.read(file_path))
    result = MenuImportService.call(json_string)

    puts ""
    puts "  Menu Import Results"
    puts "-" * 70

    result.logs.each do |log|
      indicator = log[:status] == "success" ? "✓" : "✗"
      parts = []
      parts << "Restaurant: #{log[:restaurant]}" if log[:restaurant]
      parts << "Menu: #{log[:menu]}" if log[:menu]
      parts << "Item: #{log[:item]}" if log[:item]
      parts << "Price: $#{'%.2f' % log[:price]}" if log[:price]
      parts << "— #{log[:message]}"

      puts "  #{indicator} #{parts.join(' | ')}"
    end

    failures_count = result.logs.count { |log| log[:status] != "success" }
    puts "-" * 70
    if result.success?
      puts "  Import completed (#{result.logs.size} items processed). With #{failures_count} failures."
    else
      puts "  Import failed#{result.error ? ": #{result.error}" : ''}"
    end
    puts ""

    exit(result.success? ? 0 : 1)

  rescue JSON::ParserError => e
    puts "Error: Invalid JSON — #{e.message}"
  end
end
