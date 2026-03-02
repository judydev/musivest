#!/bin/sh

# Change working directory to the root of the project
cd $CI_PRIMARY_REPOSITORY_PATH

printf "SUPABASE_URL=%s\n" "$SUPABASE_URL" >> .env
printf "SUPABASE_ANON_KEY=%s\n" "$SUPABASE_ANON_KEY" >> .env

echo "Wrote .env file."

exit 0