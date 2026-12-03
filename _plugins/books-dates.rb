require 'date'
require 'time'

# Sync each book's Jekyll document date from `finished` or `started` so
# `site.books` sorting and `jekyll-archives-v2` year archives reflect book dates.
Jekyll::Hooks.register :site, :post_read do |site|
  books = site.collections['books']
  next unless books

  books.docs.each do |doc|
    # Preserve an explicit front-matter `date` if provided.
    next if doc.data['date'] && doc.data['date'] != site.time

    raw = doc.data['finished'] || doc.data['started']
    next unless raw

    parsed =
      case raw
      when Time
        raw
      when Date
        raw.to_time
      when Integer
        Time.new(raw, 1, 1)
      else
        str = raw.to_s.strip
        str.match?(/\A\d{4}\z/) ? Time.new(str.to_i, 1, 1) : Time.parse(str)
      end

    doc.data['date'] = parsed
  end

  books.docs.sort! do |a, b|
    cmp = a.date.to_i <=> b.date.to_i
    cmp.zero? ? b.data['title'].to_s.downcase <=> a.data['title'].to_s.downcase : cmp
  end
end
