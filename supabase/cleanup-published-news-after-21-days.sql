-- OCT News 24: automatically remove published news after 21 days.
-- Run this once in Supabase Dashboard > SQL Editor as the postgres role.
-- This removes rows from public.news only; uploaded Storage files are not deleted.

create extension if not exists pg_cron with schema pg_catalog;

do $$
declare
  existing_job record;
begin
  for existing_job in
    select jobid
    from cron.job
    where jobname = 'octnews24-delete-published-news-after-21-days'
  loop
    perform cron.unschedule(existing_job.jobid);
  end loop;
end
$$;

-- Supabase pg_cron uses UTC. 21:00 UTC = 03:00 Bangladesh time (UTC+6).
select cron.schedule(
  'octnews24-delete-published-news-after-21-days',
  '0 21 * * *',
  $job$
    delete from public.news
    where is_published = true
      and created_at < now() - interval '21 days';
  $job$
);
