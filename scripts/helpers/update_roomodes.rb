#!/usr/bin/env ruby
#
# update_roomodes.rb
# Helper to add/remove modes in .roomodes YAML file
#
# Usage: ruby update_roomodes.rb <action> <target_file> <source_or_slug>
#
# Actions:
#   install    Merge source_file config into target_file (append or update)
#   remove     Remove entry with slug matching source_or_slug from target_file
#
# Arguments:
#   target_file        Path to .roomodes file
#   source_or_slug     For install: path to config.yaml
#                      For remove: slug to remove
#
# Features:
#   - Preserves unicode/emojis in output
#   - Handles missing or malformed files gracefully
#   - Updates existing mode or appends new mode
#
# Example:
#   ruby update_roomodes.rb install .roomodes agents/ios/ios-developer/config.yaml
#   ruby update_roomodes.rb remove .roomodes ios-developer
#

require 'yaml'

def usage
  puts "Usage: ruby update_roomodes.rb <install|remove> <target_file> <source_file_or_slug>"
  exit 1
end

usage if ARGV.length != 3

action = ARGV[0]
target_file = ARGV[1]
source = ARGV[2]

# Read target file
target_data = { 'customModes' => [] }
if File.exist?(target_file)
  begin
    content = File.read(target_file)
    # Handle empty files gracefully
    if content.strip.empty?
      target_data = { 'customModes' => [] }
    else
      parsed = YAML.load(content)
      if parsed && parsed.is_a?(Hash) && parsed['customModes'].is_a?(Array)
        target_data = parsed
      elsif parsed && parsed.is_a?(Hash)
        # File exists but might be malformed or missing customModes
        target_data = parsed
        target_data['customModes'] ||= []
      elsif parsed
        # Handle case where file might be just a list (legacy support)
        if parsed.is_a?(Array)
           target_data = { 'customModes' => parsed }
        else
           target_data = { 'customModes' => [] }
        end
      end
    end
  rescue => e
    puts "Error parsing target file #{target_file}: #{e.message}"
    exit 1
  end
end

case action
when 'install'
  # Read source config
  unless File.exist?(source)
    puts "Error: Source file #{source} not found"
    exit 1
  end
  
  begin
    source_config = YAML.load_file(source)
    unless source_config && source_config['slug']
      puts "Error: Invalid source config (missing slug)"
      exit 1
    end
    
    slug = source_config['slug']
    modes = target_data['customModes']
    
    # Check if mode exists
    existing_index = modes.find_index { |m| m.is_a?(Hash) && m['slug'] == slug }
    
    if existing_index
      # Update existing
      modes[existing_index] = source_config
      puts "Updated mode: #{slug}"
    else
      # Append new
      modes << source_config
      puts "Added mode: #{slug}"
    end
    
  rescue => e
    puts "Error reading source file: #{e.message}"
    exit 1
  end

when 'remove'
  slug = source
  modes = target_data['customModes']
  
  initial_count = modes.length
  modes.reject! { |m| m.is_a?(Hash) && m['slug'] == slug }
  
  if modes.length < initial_count
    puts "Removed mode: #{slug}"
  else
    puts "Mode not found: #{slug}"
  end

else
  usage
end

# Write back to target file
# We use a custom unescaping strategy because Ruby 2.6's Psych dumps unicode as \U sequences
begin
  yaml_output = target_data.to_yaml
  
  # Unescape \Uxxxxxxxx and \uxxxx sequences to restore emojis and unicode chars
  # This makes the file readable and RooCode compatible
  unescaped_yaml = yaml_output.gsub(/\\U([0-9a-fA-F]{8})/) { |m| [$1.hex].pack("U") }
                              .gsub(/\\u([0-9a-fA-F]{4})/) { |m| [$1.hex].pack("U") }
  
  File.write(target_file, unescaped_yaml)
rescue => e
  puts "Error writing target file: #{e.message}"
  exit 1
end
