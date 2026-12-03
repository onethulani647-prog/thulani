
create type public.app_role as enum ('super_admin','community_admin','community_manager','case_coordinator','business_owner','employer','project_manager','funder_viewer','org_officer','resident');

create table public.communities (
  id uuid primary key default gen_random_uuid(),
  name text not null, region text, city text, country text default 'South Africa',
  center_lat double precision, center_lng double precision,
  created_at timestamptz not null default now()
);

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text, phone text, community_id uuid references public.communities(id),
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create index on public.profiles(community_id);

create table public.user_roles (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade not null,
  role public.app_role not null,
  unique (user_id, role)
);
create index on public.user_roles(user_id);

create or replace function public.has_role(_user_id uuid, _role public.app_role)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.user_roles where user_id = _user_id and role = _role)
$$;
create or replace function public.is_admin(_user_id uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.user_roles where user_id = _user_id and role in ('super_admin','community_admin'))
$$;
create or replace function public.is_staff(_user_id uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.user_roles where user_id = _user_id and role in ('super_admin','community_admin','community_manager'))
$$;
create or replace function public.is_coordinator(_user_id uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.user_roles where user_id = _user_id and role in ('super_admin','community_admin','community_manager','case_coordinator'))
$$;

create table public.business_categories (
  id uuid primary key default gen_random_uuid(), name text not null unique, slug text not null unique
);

create table public.community_assets (
  id uuid primary key default gen_random_uuid(),
  community_id uuid references public.communities(id) on delete cascade,
  name text not null, asset_type text not null default 'facility',
  description text, lat double precision, lng double precision,
  verified boolean not null default false, is_demo boolean not null default false,
  created_by uuid, created_at timestamptz not null default now()
);
create index on public.community_assets(community_id);

create table public.community_reports (
  id uuid primary key default gen_random_uuid(),
  community_id uuid references public.communities(id) on delete set null,
  reporter_id uuid, title text not null, description text,
  category text not null default 'other',
  status text not null default 'submitted' check (status in ('submitted','under_review','verified','assigned','acknowledged','resolved','rejected')),
  priority text not null default 'medium' check (priority in ('low','medium','high','critical')),
  is_public boolean not null default true,
  location_text text, lat double precision, lng double precision,
  assigned_to uuid, is_demo boolean not null default false,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create index on public.community_reports(reporter_id);
create index on public.community_reports(status);
create index on public.community_reports(category);
create index on public.community_reports(community_id);

create table public.report_updates (
  id uuid primary key default gen_random_uuid(),
  report_id uuid not null references public.community_reports(id) on delete cascade,
  author_id uuid, status text, note text,
  created_at timestamptz not null default now()
);
create index on public.report_updates(report_id);

create table public.businesses (
  id uuid primary key default gen_random_uuid(),
  community_id uuid references public.communities(id) on delete set null,
  owner_id uuid, category_id uuid references public.business_categories(id) on delete set null,
  name text not null, description text, products text, phone text, email text, address text,
  lat double precision, lng double precision,
  status text not null default 'pending' check (status in ('pending','verified','rejected')),
  featured boolean not null default false, enquiry_count integer not null default 0,
  is_demo boolean not null default false,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create index on public.businesses(owner_id);
create index on public.businesses(category_id);
create index on public.businesses(status);
create index on public.businesses(community_id);

create table public.business_enquiries (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses(id) on delete cascade,
  sender_id uuid, kind text not null default 'enquiry' check (kind in ('enquiry','quotation')),
  message text not null, created_at timestamptz not null default now()
);
create index on public.business_enquiries(business_id);
create index on public.business_enquiries(sender_id);

create table public.suppliers (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid, business_id uuid references public.businesses(id) on delete set null,
  name text not null, category text not null default 'general', description text,
  registration_number text, contact_email text, phone text,
  status text not null default 'pending' check (status in ('pending','verified','rejected')),
  is_demo boolean not null default false, created_at timestamptz not null default now()
);
create index on public.suppliers(owner_id);
create index on public.suppliers(business_id);

create table public.procurement_opportunities (
  id uuid primary key default gen_random_uuid(),
  title text not null, description text, category text not null default 'general',
  opp_type text not null default 'rfq' check (opp_type in ('rfq','tender','notice')),
  location text, budget_estimate numeric(14,2), deadline date, eligibility text,
  status text not null default 'open' check (status in ('open','evaluating','awarded','closed')),
  awarded_supplier_id uuid references public.suppliers(id) on delete set null,
  award_rationale text, created_by uuid, is_demo boolean not null default false,
  created_at timestamptz not null default now()
);
create index on public.procurement_opportunities(awarded_supplier_id);
create index on public.procurement_opportunities(status);

create table public.quotations (
  id uuid primary key default gen_random_uuid(),
  opportunity_id uuid not null references public.procurement_opportunities(id) on delete cascade,
  supplier_id uuid references public.suppliers(id) on delete cascade,
  submitted_by uuid not null, amount numeric(14,2) not null check (amount >= 0), notes text,
  coi_declared boolean not null default false, coi_details text,
  status text not null default 'submitted' check (status in ('submitted','shortlisted','awarded','unsuccessful')),
  created_at timestamptz not null default now()
);
create index on public.quotations(opportunity_id);
create index on public.quotations(supplier_id);
create index on public.quotations(submitted_by);

create table public.jobs (
  id uuid primary key default gen_random_uuid(),
  employer_id uuid, company text not null, title text not null,
  job_type text not null default 'job' check (job_type in ('job','learnership','internship','apprenticeship','temporary','skills')),
  category text not null default 'general', location text, description text, requirements text,
  salary text, closing_date date,
  status text not null default 'open' check (status in ('open','closed')),
  is_demo boolean not null default false, created_at timestamptz not null default now()
);
create index on public.jobs(employer_id);
create index on public.jobs(status);

create table public.job_applications (
  id uuid primary key default gen_random_uuid(),
  job_id uuid not null references public.jobs(id) on delete cascade,
  applicant_id uuid not null, applicant_name text, cover_note text, cv_path text,
  status text not null default 'submitted' check (status in ('submitted','shortlisted','interview','offered','unsuccessful','withdrawn')),
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
  unique (job_id, applicant_id)
);
create index on public.job_applications(job_id);
create index on public.job_applications(applicant_id);

create table public.training_courses (
  id uuid primary key default gen_random_uuid(),
  title text not null, category text not null default 'digital_literacy', provider text,
  description text, start_date date, duration text, capacity integer, location text,
  created_by uuid, is_demo boolean not null default false, created_at timestamptz not null default now()
);

create table public.training_enrolments (
  id uuid primary key default gen_random_uuid(),
  course_id uuid not null references public.training_courses(id) on delete cascade,
  user_id uuid not null, participant_name text,
  status text not null default 'registered' check (status in ('registered','attending','completed','withdrawn')),
  sessions_attended integer not null default 0, certificate_issued boolean not null default false,
  created_at timestamptz not null default now(), unique(course_id, user_id)
);
create index on public.training_enrolments(course_id);
create index on public.training_enrolments(user_id);

create table public.organisations (
  id uuid primary key default gen_random_uuid(),
  name text not null, org_type text not null default 'npo', description text, programmes text,
  contact_email text, phone text, officer_id uuid,
  verified boolean not null default false, is_demo boolean not null default false,
  lat double precision, lng double precision,
  created_at timestamptz not null default now()
);
create index on public.organisations(officer_id);

create table public.funders (
  id uuid primary key default gen_random_uuid(),
  name text not null, funder_type text not null default 'corporate', contact_email text,
  user_id uuid, is_demo boolean not null default false, created_at timestamptz not null default now()
);
create index on public.funders(user_id);

create table public.projects (
  id uuid primary key default gen_random_uuid(),
  community_id uuid references public.communities(id) on delete set null,
  title text not null, description text, category text not null default 'infrastructure',
  status text not null default 'proposed' check (status in ('proposed','seeking_funding','approved','in_progress','on_hold','completed')),
  manager_id uuid, budget numeric(14,2) default 0, start_date date, end_date date,
  progress integer not null default 0 check (progress between 0 and 100),
  location_text text, lat double precision, lng double precision, impact_summary text,
  is_demo boolean not null default false,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create index on public.projects(manager_id);
create index on public.projects(status);
create index on public.projects(community_id);

create table public.project_funders (
  project_id uuid not null references public.projects(id) on delete cascade,
  funder_id uuid not null references public.funders(id) on delete cascade,
  primary key (project_id, funder_id)
);
create index on public.project_funders(funder_id);

create or replace function public.is_project_manager(_project_id uuid, _uid uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.projects where id = _project_id and manager_id = _uid)
$$;
create or replace function public.is_project_funder(_project_id uuid, _uid uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.project_funders pf join public.funders f on f.id = pf.funder_id
    where pf.project_id = _project_id and f.user_id = _uid)
$$;

create table public.project_milestones (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects(id) on delete cascade,
  title text not null, due_date date,
  status text not null default 'pending' check (status in ('pending','in_progress','completed')),
  completed_at timestamptz, created_at timestamptz not null default now()
);
create index on public.project_milestones(project_id);

create table public.funding_proposals (
  id uuid primary key default gen_random_uuid(),
  project_id uuid references public.projects(id) on delete set null,
  submitted_by uuid, title text not null, summary text,
  amount_requested numeric(14,2) not null default 0 check (amount_requested >= 0),
  status text not null default 'submitted' check (status in ('submitted','under_review','approved','rejected')),
  is_demo boolean not null default false,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create index on public.funding_proposals(project_id);
create index on public.funding_proposals(submitted_by);

create table public.project_transactions (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects(id) on delete cascade,
  funder_id uuid references public.funders(id) on delete set null,
  kind text not null check (kind in ('requested','approved','committed','received','spent')),
  amount numeric(14,2) not null check (amount >= 0), description text,
  txn_date date not null default current_date, recorded_by uuid,
  is_demo boolean not null default false, created_at timestamptz not null default now()
);
create index on public.project_transactions(project_id);
create index on public.project_transactions(funder_id);

create table public.environmental_observations (
  id uuid primary key default gen_random_uuid(),
  observation_type text not null default 'air' check (observation_type in ('air','dust','water','soil','tailings','waste','incident','inspection','rehabilitation')),
  title text not null, value numeric, unit text, source text not null, methodology text,
  location_text text, lat double precision, lng double precision,
  observed_at timestamptz not null default now(),
  verification text not null default 'awaiting' check (verification in ('awaiting','verified','estimated','rejected')),
  is_alert boolean not null default false, reported_by uuid, is_demo boolean not null default false,
  created_at timestamptz not null default now()
);
create index on public.environmental_observations(observation_type);

create table public.emergency_incidents (
  id uuid primary key default gen_random_uuid(),
  incident_type text not null default 'hazard' check (incident_type in ('fire','flood','structure','hazard','medical','missing_person','other')),
  title text not null, description text, location_text text, lat double precision, lng double precision,
  status text not null default 'submitted' check (status in ('submitted','under_review','verified','assigned','acknowledged','dispatched','resolved')),
  reporter_id uuid, responder_id uuid, dispatch_confirmed boolean not null default false,
  escalation_note text, resolution_note text, is_demo boolean not null default false,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create index on public.emergency_incidents(reporter_id);
create index on public.emergency_incidents(responder_id);

create table public.welfare_referrals (
  id uuid primary key default gen_random_uuid(),
  referral_type text not null default 'food' check (referral_type in ('food','clothing','youth','elderly','disability','social','other')),
  summary text not null, details text, submitted_by uuid, assigned_to uuid,
  status text not null default 'submitted' check (status in ('submitted','in_progress','referred','closed')),
  is_demo boolean not null default false, created_at timestamptz not null default now()
);
create index on public.welfare_referrals(submitted_by);
create index on public.welfare_referrals(assigned_to);

create table public.community_events (
  id uuid primary key default gen_random_uuid(),
  organisation_id uuid references public.organisations(id) on delete set null,
  title text not null, description text, event_date timestamptz, location text,
  event_type text not null default 'event' check (event_type in ('event','volunteer','consultation','welfare')),
  created_by uuid, is_demo boolean not null default false, created_at timestamptz not null default now()
);
create index on public.community_events(organisation_id);

create table public.consultations (
  id uuid primary key default gen_random_uuid(),
  kind text not null default 'announcement' check (kind in ('announcement','proposal','poll')),
  title text not null, body text, options text[] not null default '{}',
  status text not null default 'open' check (status in ('open','closed')),
  moderation text not null default 'approved' check (moderation in ('pending','approved','hidden')),
  created_by uuid, is_demo boolean not null default false, created_at timestamptz not null default now()
);

create table public.poll_votes (
  id uuid primary key default gen_random_uuid(),
  consultation_id uuid not null references public.consultations(id) on delete cascade,
  user_id uuid not null, option_index integer not null,
  created_at timestamptz not null default now(), unique(consultation_id, user_id)
);
create index on public.poll_votes(consultation_id);

create table public.consultation_comments (
  id uuid primary key default gen_random_uuid(),
  consultation_id uuid not null references public.consultations(id) on delete cascade,
  author_id uuid not null, author_name text, body text not null check (char_length(body) <= 1000),
  hidden boolean not null default false, created_at timestamptz not null default now()
);
create index on public.consultation_comments(consultation_id);

create table public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null, title text not null, body text, link text, kind text not null default 'info',
  read_at timestamptz, created_at timestamptz not null default now()
);
create index on public.notifications(user_id, created_at desc);

create table public.notification_preferences (
  user_id uuid primary key, in_app boolean not null default true,
  email boolean not null default false, sms boolean not null default false,
  reports boolean not null default true, jobs boolean not null default true,
  funding boolean not null default true, environment boolean not null default true,
  updated_at timestamptz not null default now()
);

create table public.audit_logs (
  id uuid primary key default gen_random_uuid(),
  actor_id uuid, action text not null, table_name text not null, record_id uuid,
  details jsonb, created_at timestamptz not null default now()
);
create index on public.audit_logs(created_at desc);

grant select on public.communities, public.business_categories to authenticated;
grant select, insert, update on public.profiles to authenticated;
grant select on public.user_roles to authenticated;
grant select, insert, update, delete on
  public.community_assets, public.community_reports, public.report_updates, public.businesses, public.business_enquiries,
  public.suppliers, public.procurement_opportunities, public.quotations, public.jobs, public.job_applications,
  public.training_courses, public.training_enrolments, public.organisations, public.funders, public.projects,
  public.project_funders, public.project_milestones, public.funding_proposals, public.environmental_observations,
  public.emergency_incidents, public.welfare_referrals, public.community_events, public.consultations,
  public.poll_votes, public.consultation_comments, public.notifications, public.notification_preferences
  to authenticated;
grant select, insert on public.project_transactions to authenticated;
grant select on public.audit_logs to authenticated;
grant insert, update, delete on public.communities, public.business_categories, public.user_roles to authenticated;
grant all on all tables in schema public to service_role;

alter table public.communities enable row level security;
alter table public.profiles enable row level security;
alter table public.user_roles enable row level security;
alter table public.business_categories enable row level security;
alter table public.community_assets enable row level security;
alter table public.community_reports enable row level security;
alter table public.report_updates enable row level security;
alter table public.businesses enable row level security;
alter table public.business_enquiries enable row level security;
alter table public.suppliers enable row level security;
alter table public.procurement_opportunities enable row level security;
alter table public.quotations enable row level security;
alter table public.jobs enable row level security;
alter table public.job_applications enable row level security;
alter table public.training_courses enable row level security;
alter table public.training_enrolments enable row level security;
alter table public.organisations enable row level security;
alter table public.funders enable row level security;
alter table public.projects enable row level security;
alter table public.project_funders enable row level security;
alter table public.project_milestones enable row level security;
alter table public.funding_proposals enable row level security;
alter table public.project_transactions enable row level security;
alter table public.environmental_observations enable row level security;
alter table public.emergency_incidents enable row level security;
alter table public.welfare_referrals enable row level security;
alter table public.community_events enable row level security;
alter table public.consultations enable row level security;
alter table public.poll_votes enable row level security;
alter table public.consultation_comments enable row level security;
alter table public.notifications enable row level security;
alter table public.notification_preferences enable row level security;
alter table public.audit_logs enable row level security;

create policy "read communities" on public.communities for select to authenticated using (true);
create policy "admin manage communities" on public.communities for all to authenticated using (public.is_admin(auth.uid())) with check (public.is_admin(auth.uid()));
create policy "read categories" on public.business_categories for select to authenticated using (true);
create policy "admin manage categories" on public.business_categories for all to authenticated using (public.is_admin(auth.uid())) with check (public.is_admin(auth.uid()));

create policy "own profile read" on public.profiles for select to authenticated using (id = auth.uid() or public.is_coordinator(auth.uid()));
create policy "own profile insert" on public.profiles for insert to authenticated with check (id = auth.uid());
create policy "own profile update" on public.profiles for update to authenticated using (id = auth.uid()) with check (id = auth.uid());

create policy "own roles read" on public.user_roles for select to authenticated using (user_id = auth.uid() or public.is_admin(auth.uid()));
create policy "admin insert roles" on public.user_roles for insert to authenticated with check (public.is_admin(auth.uid()) and (role <> 'super_admin' or public.has_role(auth.uid(),'super_admin')));
create policy "admin delete roles" on public.user_roles for delete to authenticated using (public.is_admin(auth.uid()) and (role <> 'super_admin' or public.has_role(auth.uid(),'super_admin')));

create policy "read assets" on public.community_assets for select to authenticated using (true);
create policy "staff write assets" on public.community_assets for all to authenticated using (public.is_staff(auth.uid())) with check (public.is_staff(auth.uid()));

create policy "read reports" on public.community_reports for select to authenticated using (is_public or reporter_id = auth.uid() or public.is_coordinator(auth.uid()));
create policy "create reports" on public.community_reports for insert to authenticated with check (reporter_id = auth.uid() and status = 'submitted');
create policy "coord update reports" on public.community_reports for update to authenticated using (public.is_coordinator(auth.uid())) with check (public.is_coordinator(auth.uid()));
create policy "admin delete reports" on public.community_reports for delete to authenticated using (public.is_admin(auth.uid()));

create policy "read report updates" on public.report_updates for select to authenticated using (exists (select 1 from public.community_reports r where r.id = report_id));
create policy "coord add updates" on public.report_updates for insert to authenticated with check (public.is_coordinator(auth.uid()) and author_id = auth.uid());

create policy "read businesses" on public.businesses for select to authenticated using (status = 'verified' or owner_id = auth.uid() or public.is_staff(auth.uid()));
create policy "register business" on public.businesses for insert to authenticated with check (owner_id = auth.uid() and status = 'pending' and featured = false);
create policy "update business" on public.businesses for update to authenticated using (owner_id = auth.uid() or public.is_staff(auth.uid())) with check (public.is_staff(auth.uid()) or (owner_id = auth.uid() and status = 'pending' and featured = false));
create policy "delete business" on public.businesses for delete to authenticated using (owner_id = auth.uid() or public.is_admin(auth.uid()));

create policy "read enquiries" on public.business_enquiries for select to authenticated using (sender_id = auth.uid() or public.is_staff(auth.uid()) or exists (select 1 from public.businesses b where b.id = business_id and b.owner_id = auth.uid()));
create policy "send enquiry" on public.business_enquiries for insert to authenticated with check (sender_id = auth.uid());

create policy "read suppliers" on public.suppliers for select to authenticated using (status = 'verified' or owner_id = auth.uid() or public.is_staff(auth.uid()) or public.has_role(auth.uid(),'project_manager'));
create policy "register supplier" on public.suppliers for insert to authenticated with check (owner_id = auth.uid() and status = 'pending');
create policy "update supplier" on public.suppliers for update to authenticated using (owner_id = auth.uid() or public.is_staff(auth.uid())) with check (public.is_staff(auth.uid()) or (owner_id = auth.uid() and status = 'pending'));

create policy "read procurement" on public.procurement_opportunities for select to authenticated using (true);
create policy "manage procurement" on public.procurement_opportunities for all to authenticated using (public.is_staff(auth.uid()) or public.has_role(auth.uid(),'project_manager')) with check (public.is_staff(auth.uid()) or public.has_role(auth.uid(),'project_manager'));

create policy "read quotations" on public.quotations for select to authenticated using (submitted_by = auth.uid() or public.is_staff(auth.uid()) or public.has_role(auth.uid(),'project_manager'));
create policy "submit quotation" on public.quotations for insert to authenticated with check (submitted_by = auth.uid() and status = 'submitted');
create policy "evaluate quotation" on public.quotations for update to authenticated using (public.is_staff(auth.uid()) or public.has_role(auth.uid(),'project_manager')) with check (public.is_staff(auth.uid()) or public.has_role(auth.uid(),'project_manager'));

create policy "read jobs" on public.jobs for select to authenticated using (status = 'open' or employer_id = auth.uid() or public.is_staff(auth.uid()));
create policy "post jobs" on public.jobs for insert to authenticated with check (employer_id = auth.uid() and (public.has_role(auth.uid(),'employer') or public.has_role(auth.uid(),'business_owner') or public.is_staff(auth.uid())));
create policy "update jobs" on public.jobs for update to authenticated using (employer_id = auth.uid() or public.is_staff(auth.uid())) with check (employer_id = auth.uid() or public.is_staff(auth.uid()));
create policy "delete jobs" on public.jobs for delete to authenticated using (employer_id = auth.uid() or public.is_staff(auth.uid()));

create policy "read applications" on public.job_applications for select to authenticated using (applicant_id = auth.uid() or public.is_staff(auth.uid()) or exists (select 1 from public.jobs j where j.id = job_id and j.employer_id = auth.uid()));
create policy "apply" on public.job_applications for insert to authenticated with check (applicant_id = auth.uid() and status = 'submitted');
create policy "update applications" on public.job_applications for update to authenticated using (applicant_id = auth.uid() or public.is_staff(auth.uid()) or exists (select 1 from public.jobs j where j.id = job_id and j.employer_id = auth.uid())) with check (public.is_staff(auth.uid()) or exists (select 1 from public.jobs j where j.id = job_id and j.employer_id = auth.uid()) or (applicant_id = auth.uid() and status = 'withdrawn'));

create policy "read courses" on public.training_courses for select to authenticated using (true);
create policy "manage courses" on public.training_courses for all to authenticated using (public.is_staff(auth.uid()) or public.has_role(auth.uid(),'org_officer')) with check (public.is_staff(auth.uid()) or public.has_role(auth.uid(),'org_officer'));

create policy "read enrolments" on public.training_enrolments for select to authenticated using (user_id = auth.uid() or public.is_staff(auth.uid()) or public.has_role(auth.uid(),'org_officer'));
create policy "enrol" on public.training_enrolments for insert to authenticated with check (user_id = auth.uid() and status = 'registered' and certificate_issued = false and sessions_attended = 0);
create policy "manage enrolments" on public.training_enrolments for update to authenticated using (public.is_staff(auth.uid()) or public.has_role(auth.uid(),'org_officer')) with check (public.is_staff(auth.uid()) or public.has_role(auth.uid(),'org_officer'));

create policy "read orgs" on public.organisations for select to authenticated using (true);
create policy "register org" on public.organisations for insert to authenticated with check (officer_id = auth.uid() and verified = false);
create policy "update org" on public.organisations for update to authenticated using (officer_id = auth.uid() or public.is_staff(auth.uid())) with check (public.is_staff(auth.uid()) or (officer_id = auth.uid() and verified = false));

create policy "read funders" on public.funders for select to authenticated using (public.is_staff(auth.uid()) or user_id = auth.uid());
create policy "manage funders" on public.funders for all to authenticated using (public.is_admin(auth.uid())) with check (public.is_admin(auth.uid()));

create policy "read projects" on public.projects for select to authenticated using (true);
create policy "create projects" on public.projects for insert to authenticated with check (public.is_staff(auth.uid()) or (public.has_role(auth.uid(),'project_manager') and manager_id = auth.uid()));
create policy "update projects" on public.projects for update to authenticated using (public.is_staff(auth.uid()) or manager_id = auth.uid()) with check (public.is_staff(auth.uid()) or manager_id = auth.uid());
create policy "delete projects" on public.projects for delete to authenticated using (public.is_admin(auth.uid()));

create policy "read project funders" on public.project_funders for select to authenticated using (public.is_staff(auth.uid()) or public.is_project_manager(project_id, auth.uid()) or public.is_project_funder(project_id, auth.uid()));
create policy "admin project funders" on public.project_funders for all to authenticated using (public.is_admin(auth.uid())) with check (public.is_admin(auth.uid()));

create policy "read milestones" on public.project_milestones for select to authenticated using (true);
create policy "manage milestones" on public.project_milestones for all to authenticated using (public.is_staff(auth.uid()) or public.is_project_manager(project_id, auth.uid())) with check (public.is_staff(auth.uid()) or public.is_project_manager(project_id, auth.uid()));

create policy "read proposals" on public.funding_proposals for select to authenticated using (submitted_by = auth.uid() or public.is_staff(auth.uid()) or public.has_role(auth.uid(),'funder_viewer'));
create policy "submit proposal" on public.funding_proposals for insert to authenticated with check (submitted_by = auth.uid() and status = 'submitted');
create policy "review proposal" on public.funding_proposals for update to authenticated using (public.is_staff(auth.uid())) with check (public.is_staff(auth.uid()));

create policy "read transactions" on public.project_transactions for select to authenticated using (public.is_staff(auth.uid()) or public.is_project_manager(project_id, auth.uid()) or public.is_project_funder(project_id, auth.uid()));
create policy "record transactions" on public.project_transactions for insert to authenticated with check (recorded_by = auth.uid() and (public.is_staff(auth.uid()) or public.is_project_manager(project_id, auth.uid())));

create policy "read env" on public.environmental_observations for select to authenticated using (true);
create policy "submit env" on public.environmental_observations for insert to authenticated with check (reported_by = auth.uid() and (verification = 'awaiting' or public.is_staff(auth.uid())));
create policy "staff env" on public.environmental_observations for update to authenticated using (public.is_staff(auth.uid())) with check (public.is_staff(auth.uid()));
create policy "staff env delete" on public.environmental_observations for delete to authenticated using (public.is_admin(auth.uid()));

create policy "read incidents" on public.emergency_incidents for select to authenticated using (reporter_id = auth.uid() or responder_id = auth.uid() or public.is_coordinator(auth.uid()));
create policy "report incident" on public.emergency_incidents for insert to authenticated with check (reporter_id = auth.uid() and status = 'submitted' and dispatch_confirmed = false);
create policy "manage incident" on public.emergency_incidents for update to authenticated using (public.is_coordinator(auth.uid()) or responder_id = auth.uid()) with check (public.is_coordinator(auth.uid()) or responder_id = auth.uid());

create policy "read welfare" on public.welfare_referrals for select to authenticated using (submitted_by = auth.uid() or public.has_role(auth.uid(),'case_coordinator') or public.is_admin(auth.uid()));
create policy "submit welfare" on public.welfare_referrals for insert to authenticated with check (submitted_by = auth.uid() and status = 'submitted');
create policy "manage welfare" on public.welfare_referrals for update to authenticated using (public.has_role(auth.uid(),'case_coordinator') or public.is_admin(auth.uid())) with check (public.has_role(auth.uid(),'case_coordinator') or public.is_admin(auth.uid()));

create policy "read events" on public.community_events for select to authenticated using (true);
create policy "manage events" on public.community_events for all to authenticated using (public.is_staff(auth.uid()) or (public.has_role(auth.uid(),'org_officer') and created_by = auth.uid())) with check (public.is_staff(auth.uid()) or (public.has_role(auth.uid(),'org_officer') and created_by = auth.uid()));

create policy "read consultations" on public.consultations for select to authenticated using (moderation = 'approved' or created_by = auth.uid() or public.is_staff(auth.uid()));
create policy "create consultations" on public.consultations for insert to authenticated with check (created_by = auth.uid() and (public.is_staff(auth.uid()) or (kind = 'proposal' and moderation = 'pending')));
create policy "moderate consultations" on public.consultations for update to authenticated using (public.is_staff(auth.uid())) with check (public.is_staff(auth.uid()));

create policy "read votes" on public.poll_votes for select to authenticated using (true);
create policy "vote" on public.poll_votes for insert to authenticated with check (user_id = auth.uid());

create policy "read comments" on public.consultation_comments for select to authenticated using (not hidden or author_id = auth.uid() or public.is_staff(auth.uid()));
create policy "comment" on public.consultation_comments for insert to authenticated with check (author_id = auth.uid() and hidden = false);
create policy "moderate comments" on public.consultation_comments for update to authenticated using (public.is_staff(auth.uid())) with check (public.is_staff(auth.uid()));

create policy "own notifications" on public.notifications for select to authenticated using (user_id = auth.uid());
create policy "own notifications update" on public.notifications for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "own notifications delete" on public.notifications for delete to authenticated using (user_id = auth.uid());
create policy "own prefs" on public.notification_preferences for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

create policy "admin audit" on public.audit_logs for select to authenticated using (public.is_admin(auth.uid()));

revoke execute on function public.has_role(uuid, public.app_role) from public, anon;
grant execute on function public.has_role(uuid, public.app_role) to authenticated, service_role;
revoke execute on function public.is_admin(uuid), public.is_staff(uuid), public.is_coordinator(uuid), public.is_project_manager(uuid,uuid), public.is_project_funder(uuid,uuid) from public, anon;
grant execute on function public.is_admin(uuid), public.is_staff(uuid), public.is_coordinator(uuid), public.is_project_manager(uuid,uuid), public.is_project_funder(uuid,uuid) to authenticated, service_role;

create or replace function public.touch_updated_at() returns trigger language plpgsql set search_path = public as $$
begin new.updated_at = now(); return new; end $$;
create trigger t_upd before update on public.community_reports for each row execute function public.touch_updated_at();
create trigger t_upd before update on public.businesses for each row execute function public.touch_updated_at();
create trigger t_upd before update on public.projects for each row execute function public.touch_updated_at();
create trigger t_upd before update on public.funding_proposals for each row execute function public.touch_updated_at();
create trigger t_upd before update on public.emergency_incidents for each row execute function public.touch_updated_at();
create trigger t_upd before update on public.job_applications for each row execute function public.touch_updated_at();
create trigger t_upd before update on public.profiles for each row execute function public.touch_updated_at();

create or replace function public.guard_dispatch() returns trigger language plpgsql set search_path = public as $$
begin
  if new.status = 'dispatched' and not new.dispatch_confirmed then
    raise exception 'An incident can only be marked dispatched after an authorised responder confirms dispatch';
  end if;
  return new;
end $$;
create trigger t_dispatch before insert or update on public.emergency_incidents for each row execute function public.guard_dispatch();

create or replace function public.write_audit() returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into public.audit_logs(actor_id, action, table_name, record_id, details)
  values (auth.uid(), lower(tg_op), tg_table_name,
    case when tg_op = 'DELETE' then old.id else new.id end,
    case when tg_op = 'DELETE' then to_jsonb(old) when tg_op = 'INSERT' then to_jsonb(new)
         else jsonb_build_object('before', to_jsonb(old), 'after', to_jsonb(new)) end);
  return coalesce(new, old);
end $$;
create trigger t_audit after insert or update or delete on public.businesses for each row execute function public.write_audit();
create trigger t_audit after insert or update or delete on public.projects for each row execute function public.write_audit();
create trigger t_audit after insert or update or delete on public.project_transactions for each row execute function public.write_audit();
create trigger t_audit after insert or update or delete on public.funding_proposals for each row execute function public.write_audit();
create trigger t_audit after insert or update or delete on public.user_roles for each row execute function public.write_audit();
create trigger t_audit after update or delete on public.community_reports for each row execute function public.write_audit();
create trigger t_audit after update or delete on public.emergency_incidents for each row execute function public.write_audit();
create trigger t_audit after insert or update or delete on public.procurement_opportunities for each row execute function public.write_audit();
create trigger t_audit after insert or update on public.quotations for each row execute function public.write_audit();
create trigger t_audit after update on public.suppliers for each row execute function public.write_audit();

create or replace function public.notify_user(_uid uuid, _title text, _body text, _link text, _kind text)
returns void language plpgsql security definer set search_path = public as $$
begin
  if _uid is null then return; end if;
  insert into public.notifications(user_id, title, body, link, kind) values (_uid, _title, _body, _link, _kind);
end $$;
revoke execute on function public.notify_user(uuid,text,text,text,text) from public, anon, authenticated;

create or replace function public.on_report_change() returns trigger language plpgsql security definer set search_path = public as $$
begin
  if new.status is distinct from old.status then
    perform public.notify_user(new.reporter_id, 'Report status updated', '"' || new.title || '" is now ' || replace(new.status,'_',' '), '/reports', 'report');
  end if;
  return new;
end $$;
create trigger t_notify after update on public.community_reports for each row execute function public.on_report_change();

create or replace function public.on_application_change() returns trigger language plpgsql security definer set search_path = public as $$
declare jt text; emp uuid;
begin
  select title, employer_id into jt, emp from public.jobs where id = new.job_id;
  if tg_op = 'INSERT' then
    perform public.notify_user(emp, 'New job application', 'A candidate applied for ' || coalesce(jt,'your vacancy'), '/jobs', 'job');
  elsif new.status is distinct from old.status then
    perform public.notify_user(new.applicant_id, 'Application update', 'Your application for ' || coalesce(jt,'a vacancy') || ' is now ' || new.status, '/jobs', 'job');
  end if;
  return new;
end $$;
create trigger t_notify after insert or update on public.job_applications for each row execute function public.on_application_change();

create or replace function public.on_business_change() returns trigger language plpgsql security definer set search_path = public as $$
begin
  if new.status is distinct from old.status then
    perform public.notify_user(new.owner_id, 'Business verification', new.name || ' is now ' || new.status, '/marketplace', 'business');
  end if;
  return new;
end $$;
create trigger t_notify after update on public.businesses for each row execute function public.on_business_change();

create or replace function public.on_proposal_change() returns trigger language plpgsql security definer set search_path = public as $$
begin
  if new.status is distinct from old.status then
    perform public.notify_user(new.submitted_by, 'Funding proposal update', '"' || new.title || '" is now ' || replace(new.status,'_',' '), '/projects', 'funding');
  end if;
  return new;
end $$;
create trigger t_notify after update on public.funding_proposals for each row execute function public.on_proposal_change();

create or replace function public.on_incident_change() returns trigger language plpgsql security definer set search_path = public as $$
begin
  if new.status is distinct from old.status then
    perform public.notify_user(new.reporter_id, 'Incident update', '"' || new.title || '" is now ' || new.status, '/emergency', 'emergency');
  end if;
  return new;
end $$;
create trigger t_notify after update on public.emergency_incidents for each row execute function public.on_incident_change();

create or replace function public.handle_new_user() returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles(id, full_name, community_id)
  values (new.id, coalesce(new.raw_user_meta_data->>'full_name', new.raw_user_meta_data->>'name', split_part(new.email,'@',1)),
          (select id from public.communities order by created_at limit 1));
  insert into public.user_roles(user_id, role) values (new.id, 'resident');
  if not exists (select 1 from public.user_roles where role = 'super_admin') then
    insert into public.user_roles(user_id, role) values (new.id, 'super_admin');
  end if;
  insert into public.notification_preferences(user_id) values (new.id);
  return new;
end $$;
create trigger on_auth_user_created after insert on auth.users for each row execute function public.handle_new_user();

create or replace function public.purge_demo_data() returns integer language plpgsql security definer set search_path = public as $$
declare n integer := 0; c integer;
begin
  if not public.is_admin(auth.uid()) then raise exception 'Only administrators can remove demonstration data'; end if;
  delete from public.project_transactions where is_demo; get diagnostics c = row_count; n := n + c;
  delete from public.funding_proposals where is_demo; get diagnostics c = row_count; n := n + c;
  delete from public.projects where is_demo; get diagnostics c = row_count; n := n + c;
  delete from public.funders where is_demo; get diagnostics c = row_count; n := n + c;
  delete from public.community_reports where is_demo; get diagnostics c = row_count; n := n + c;
  delete from public.procurement_opportunities where is_demo; get diagnostics c = row_count; n := n + c;
  delete from public.suppliers where is_demo; get diagnostics c = row_count; n := n + c;
  delete from public.businesses where is_demo; get diagnostics c = row_count; n := n + c;
  delete from public.jobs where is_demo; get diagnostics c = row_count; n := n + c;
  delete from public.training_courses where is_demo; get diagnostics c = row_count; n := n + c;
  delete from public.community_events where is_demo; get diagnostics c = row_count; n := n + c;
  delete from public.organisations where is_demo; get diagnostics c = row_count; n := n + c;
  delete from public.environmental_observations where is_demo; get diagnostics c = row_count; n := n + c;
  delete from public.emergency_incidents where is_demo; get diagnostics c = row_count; n := n + c;
  delete from public.welfare_referrals where is_demo; get diagnostics c = row_count; n := n + c;
  delete from public.consultations where is_demo; get diagnostics c = row_count; n := n + c;
  delete from public.community_assets where is_demo; get diagnostics c = row_count; n := n + c;
  insert into public.audit_logs(actor_id, action, table_name, details) values (auth.uid(), 'purge_demo', 'all', jsonb_build_object('rows', n));
  return n;
end $$;
revoke execute on function public.purge_demo_data() from public, anon;
grant execute on function public.purge_demo_data() to authenticated;

alter publication supabase_realtime add table public.community_reports, public.jobs, public.businesses, public.projects, public.funding_proposals, public.environmental_observations, public.notifications, public.emergency_incidents;

create policy "own docs read" on storage.objects for select to authenticated using (bucket_id = 'documents' and ((storage.foldername(name))[1] = auth.uid()::text or public.is_staff(auth.uid())));
create policy "own docs write" on storage.objects for insert to authenticated with check (bucket_id = 'documents' and (storage.foldername(name))[1] = auth.uid()::text);

insert into public.communities(id, name, region, city, center_lat, center_lng) values
 ('11111111-1111-1111-1111-111111111111','Doornkop / Thulani Snake Park','Soweto','Johannesburg',-26.215,27.795);

insert into public.business_categories(name, slug) values
 ('Retail & spaza shops','retail'),('Food & catering','food'),('Construction','construction'),('Cleaning','cleaning'),
 ('Transport','transport'),('Mechanics','mechanics'),('Hair & beauty','beauty'),('Agriculture','agriculture'),
 ('Recycling','recycling'),('Manufacturing','manufacturing'),('Technology','technology'),('Professional services','professional');

insert into public.businesses(community_id, category_id, name, description, products, phone, status, featured, is_demo, lat, lng, address)
select '11111111-1111-1111-1111-111111111111', c.id, v.name, v.descr, v.products, v.phone, v.status, v.featured, true, v.lat, v.lng, 'DEMO location (approximate)'
from (values
 ('retail','DEMO Spaza Corner','Sample spaza shop record for demonstration.','Groceries, airtime, bread','000 000 0001','verified',true,-26.212,27.792),
 ('food','DEMO Kasi Kitchen Catering','Sample catering business.','Event catering, school meals','000 000 0002','verified',true,-26.217,27.799),
 ('construction','DEMO Build-Up Contractors','Sample construction SMME.','Paving, brickwork, renovations','000 000 0003','verified',false,-26.219,27.790),
 ('recycling','DEMO Green Loop Recyclers','Sample recycling cooperative.','Plastic & cardboard collection','000 000 0004','pending',false,-26.210,27.801),
 ('technology','DEMO Snake Park Digital Hub','Sample tech services provider.','Printing, Wi-Fi, device repair','000 000 0005','verified',true,-26.214,27.797),
 ('beauty','DEMO Glow Salon','Sample hair & beauty salon.','Braids, cuts, nails','000 000 0006','pending',false,-26.216,27.793)
) as v(slug,name,descr,products,phone,status,featured,lat,lng)
join public.business_categories c on c.slug = v.slug;

insert into public.community_assets(community_id, name, asset_type, description, lat, lng, verified, is_demo) values
 ('11111111-1111-1111-1111-111111111111','DEMO Community Hall','facility','Sample public facility; position approximate.',-26.2135,27.7945,false,true),
 ('11111111-1111-1111-1111-111111111111','DEMO Community Food Garden','garden','Sample community garden; position approximate.',-26.2180,27.7965,false,true),
 ('11111111-1111-1111-1111-111111111111','DEMO Clinic (sample)','facility','Sample facility; not an official record.',-26.2110,27.7980,false,true);

insert into public.community_reports(community_id, title, description, category, status, priority, location_text, lat, lng, is_demo, created_at) values
 ('11111111-1111-1111-1111-111111111111','DEMO Blocked stormwater drain','Sample report: drain overflowing after rain.','drainage','verified','high','DEMO area A',-26.2125,27.7930,true, now() - interval '6 days'),
 ('11111111-1111-1111-1111-111111111111','DEMO Drain collapse near open field','Sample report.','drainage','under_review','medium','DEMO area A',-26.2131,27.7938,true, now() - interval '3 days'),
 ('11111111-1111-1111-1111-111111111111','DEMO Streetlight not working','Sample report.','electricity','submitted','medium','DEMO area B',-26.2170,27.7990,true, now() - interval '2 days'),
 ('11111111-1111-1111-1111-111111111111','DEMO Illegal dumping site','Sample report.','waste','assigned','high','DEMO area C',-26.2195,27.7915,true, now() - interval '9 days'),
 ('11111111-1111-1111-1111-111111111111','DEMO Water leak on main line','Sample report.','water','resolved','high','DEMO area B',-26.2160,27.7975,true, now() - interval '14 days'),
 ('11111111-1111-1111-1111-111111111111','DEMO Pothole on access road','Sample report.','roads','acknowledged','low','DEMO area D',-26.2105,27.7955,true, now() - interval '5 days');

insert into public.jobs(company, title, job_type, category, location, description, requirements, salary, closing_date, is_demo) values
 ('DEMO Build-Up Contractors','DEMO General Worker (Paving)','temporary','construction','Doornkop','Sample vacancy for demonstration only.','Physically fit; local resident preferred','DEMO',current_date + 21,true),
 ('DEMO Snake Park Digital Hub','DEMO Digital Skills Learnership','learnership','technology','Doornkop','Sample 12-month learnership.','Matric; aged 18–35','Stipend (DEMO)',current_date + 30,true),
 ('DEMO Kasi Kitchen Catering','DEMO Kitchen Assistant','job','food','Thulani','Sample vacancy.','Food handling experience','DEMO',current_date + 14,true),
 ('DEMO Green Loop Recyclers','DEMO Recycling Intern','internship','recycling','Doornkop','Sample internship.','Interest in environment','Stipend (DEMO)',current_date + 10,true);

insert into public.training_courses(title, category, provider, description, start_date, duration, capacity, location, is_demo) values
 ('DEMO Digital Literacy Basics','digital_literacy','DEMO Provider','Sample course: computers, email, internet safety.',current_date + 7,'4 weeks',30,'DEMO Community Hall',true),
 ('DEMO Intro to Coding','coding','DEMO Provider','Sample course: HTML, CSS and JavaScript.',current_date + 14,'8 weeks',20,'DEMO Digital Hub',true),
 ('DEMO AI for Small Business','ai','DEMO Provider','Sample course on practical AI tools.',current_date + 21,'2 weeks',25,'Online',true),
 ('DEMO Start Your Business','entrepreneurship','DEMO Provider','Sample entrepreneurship programme.',current_date + 10,'6 weeks',25,'DEMO Community Hall',true),
 ('DEMO CV & Interview Prep','cv','DEMO Provider','Sample workshop.',current_date + 3,'1 day',40,'DEMO Community Hall',true);

insert into public.organisations(name, org_type, description, programmes, contact_email, verified, is_demo) values
 ('DEMO Thulani Youth Forum','youth','Sample youth organisation record.','Youth dialogues, sport','demo@example.org',false,true),
 ('DEMO Doornkop Women''s Cooperative','cooperative','Sample cooperative record.','Sewing, food garden','demo@example.org',false,true),
 ('DEMO Elders Care Circle','npo','Sample elderly-support NPO.','Home visits, meals','demo@example.org',false,true);

insert into public.funders(id, name, funder_type, is_demo) values
 ('22222222-2222-2222-2222-222222222221','DEMO Corporate Foundation','corporate',true),
 ('22222222-2222-2222-2222-222222222222','DEMO Development Fund','dfi',true);

insert into public.projects(id, community_id, title, description, category, status, budget, start_date, end_date, progress, location_text, lat, lng, impact_summary, is_demo) values
 ('33333333-3333-3333-3333-333333333331','11111111-1111-1111-1111-111111111111','DEMO Stormwater Drainage Upgrade','Sample infrastructure project.','infrastructure','in_progress',850000,current_date - 60,current_date + 120,45,'DEMO area A',-26.2128,27.7934,'Sample: reduced flooding',true),
 ('33333333-3333-3333-3333-333333333332','11111111-1111-1111-1111-111111111111','DEMO Youth Digital Hub','Sample skills project.','education','seeking_funding',420000,current_date + 30,current_date + 365,0,'DEMO Digital Hub',-26.2140,27.7970,null,true),
 ('33333333-3333-3333-3333-333333333333','11111111-1111-1111-1111-111111111111','DEMO Community Food Garden Expansion','Sample agriculture project.','agriculture','approved',150000,current_date - 10,current_date + 90,10,'DEMO garden',-26.2180,27.7965,null,true),
 ('33333333-3333-3333-3333-333333333334','11111111-1111-1111-1111-111111111111','DEMO Mine Dump Rehabilitation Study','Sample environmental project.','environment','proposed',300000,null,null,0,'DEMO tailings area',-26.2220,27.7880,null,true);

insert into public.project_funders values
 ('33333333-3333-3333-3333-333333333331','22222222-2222-2222-2222-222222222221'),
 ('33333333-3333-3333-3333-333333333333','22222222-2222-2222-2222-222222222222');

insert into public.project_milestones(project_id, title, due_date, status) values
 ('33333333-3333-3333-3333-333333333331','DEMO Site assessment',current_date - 40,'completed'),
 ('33333333-3333-3333-3333-333333333331','DEMO Procure local suppliers',current_date - 5,'in_progress'),
 ('33333333-3333-3333-3333-333333333331','DEMO Phase 1 construction',current_date + 45,'pending'),
 ('33333333-3333-3333-3333-333333333333','DEMO Soil preparation',current_date + 15,'pending');

insert into public.project_transactions(project_id, funder_id, kind, amount, description, is_demo) values
 ('33333333-3333-3333-3333-333333333331','22222222-2222-2222-2222-222222222221','requested',850000,'DEMO request',true),
 ('33333333-3333-3333-3333-333333333331','22222222-2222-2222-2222-222222222221','approved',800000,'DEMO approval',true),
 ('33333333-3333-3333-3333-333333333331','22222222-2222-2222-2222-222222222221','committed',800000,'DEMO commitment',true),
 ('33333333-3333-3333-3333-333333333331','22222222-2222-2222-2222-222222222221','received',400000,'DEMO tranche 1',true),
 ('33333333-3333-3333-3333-333333333331',null,'spent',310000,'DEMO materials & labour',true),
 ('33333333-3333-3333-3333-333333333333','22222222-2222-2222-2222-222222222222','committed',150000,'DEMO commitment',true),
 ('33333333-3333-3333-3333-333333333333','22222222-2222-2222-2222-222222222222','received',50000,'DEMO tranche 1',true);

insert into public.funding_proposals(project_id, title, summary, amount_requested, status, is_demo) values
 ('33333333-3333-3333-3333-333333333332','DEMO Youth Digital Hub funding','Sample proposal.',420000,'under_review',true),
 ('33333333-3333-3333-3333-333333333334','DEMO Rehabilitation study funding','Sample proposal.',300000,'submitted',true);

insert into public.suppliers(id, name, category, description, status, is_demo) values
 ('44444444-4444-4444-4444-444444444441','DEMO Build-Up Contractors','construction','Sample supplier record.','verified',true),
 ('44444444-4444-4444-4444-444444444442','DEMO Kasi Kitchen Catering','catering','Sample supplier record.','verified',true),
 ('44444444-4444-4444-4444-444444444443','DEMO Clean Sweep Services','cleaning','Sample supplier record.','pending',true);

insert into public.procurement_opportunities(title, description, category, opp_type, location, budget_estimate, deadline, eligibility, status, awarded_supplier_id, award_rationale, is_demo) values
 ('DEMO Paving labour for drainage project','Sample RFQ.','construction','rfq','Doornkop',120000,current_date + 12,'Local SMMEs, CSD registered','open',null,null,true),
 ('DEMO Catering for community workshop','Sample RFQ.','catering','rfq','Doornkop',15000,current_date + 5,'Local food businesses','open',null,null,true),
 ('DEMO Site cleaning services','Sample notice.','cleaning','tender','Thulani',60000,current_date - 10,'Local cooperatives','awarded','44444444-4444-4444-4444-444444444443','DEMO: lowest compliant quote, no conflicts declared',true);

insert into public.environmental_observations(observation_type, title, value, unit, source, methodology, location_text, lat, lng, observed_at, verification, is_alert, is_demo) values
 ('dust','DEMO Dust fallout reading',null,'mg/m²/day','DEMO sample record (not a real measurement)','Dust bucket (illustrative)','DEMO tailings edge',-26.2215,27.7890, now() - interval '4 days','awaiting',true,true),
 ('air','DEMO PM2.5 observation',null,'µg/m³','DEMO sample record (not a real measurement)','Low-cost sensor (illustrative)','DEMO area B',-26.2165,27.7985, now() - interval '2 days','estimated',false,true),
 ('water','DEMO Stream water sample',null,'pH','DEMO sample record (not a real measurement)','Lab analysis (illustrative)','DEMO stream',-26.2200,27.7940, now() - interval '10 days','awaiting',false,true),
 ('tailings','DEMO Tailings inspection note',null,null,'DEMO sample record','Visual inspection (illustrative)','DEMO tailings area',-26.2225,27.7875, now() - interval '7 days','awaiting',false,true),
 ('waste','DEMO Waste hotspot observation',null,null,'DEMO sample record','Community observation','DEMO area C',-26.2195,27.7915, now() - interval '1 day','awaiting',false,true);

insert into public.emergency_incidents(incident_type, title, description, location_text, status, is_demo) values
 ('flood','DEMO Localised flooding after storm','Sample incident record.','DEMO area A','verified',true),
 ('structure','DEMO Unsafe wall reported','Sample incident record.','DEMO area D','under_review',true);

insert into public.welfare_referrals(referral_type, summary, status, is_demo) values
 ('food','DEMO Food parcel referral (no personal data)','in_progress',true),
 ('elderly','DEMO Elderly home-visit referral (no personal data)','submitted',true);

insert into public.community_events(title, description, event_date, location, event_type, is_demo) values
 ('DEMO Community clean-up day','Sample volunteer event.', now() + interval '10 days','DEMO Community Hall','volunteer',true),
 ('DEMO Ward development consultation','Sample consultation meeting.', now() + interval '17 days','DEMO Community Hall','consultation',true);

insert into public.consultations(kind, title, body, options, status, moderation, is_demo) values
 ('announcement','DEMO Water maintenance notice','Sample announcement for demonstration.','{}','open','approved',true),
 ('poll','DEMO Which development priority matters most?','Non-binding sample poll.','{"Drainage & roads","Youth skills hub","Food gardens","Safety lighting"}','open','approved',true),
 ('proposal','DEMO Proposal: weekly youth market','Sample community proposal.','{}','open','approved',true);
