email    = ENV.fetch("SEED_ADMIN_EMAIL")
password = ENV.fetch("SEED_ADMIN_PASSWORD")

Admin.find_or_create_by!(email: email.downcase) do |admin|
  admin.password              = password
  admin.password_confirmation = password
end

puts "Seed complete: #{Admin.count} admin(s) in DB."
