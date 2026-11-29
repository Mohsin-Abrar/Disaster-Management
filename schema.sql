-- Run this in pgAdmin: right-click the disaster_management database > Query Tool > paste > Run (F5)

create table if not exists incidents (
  id serial primary key,
  title varchar(150) not null,
  type varchar(30) not null check (type in ('Flood','Earthquake','Fire','Storm','Landslide','Medical emergency','Other')),
  severity varchar(10) not null default 'Medium' check (severity in ('Low','Medium','High','Critical')),
  status varchar(15) not null default 'Reported' check (status in ('Reported','Verified','In progress','Resolved')),
  location varchar(200) not null,
  latitude double precision check (latitude between -90 and 90),
  longitude double precision check (longitude between -180 and 180),
  reporter_name varchar(100),
  reporter_phone varchar(30),
  description text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists shelters (
  id serial primary key,
  name varchar(120) not null,
  location varchar(200) not null,
  capacity int not null check (capacity > 0),
  occupied int not null default 0 check (occupied >= 0),
  contact varchar(100),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (occupied <= capacity)
);

create table if not exists volunteers (
  id serial primary key,
  name varchar(100) not null,
  phone varchar(30) not null,
  skill varchar(30) not null check (skill in ('Medical','Search & rescue','Logistics','Food & water','Transport','Communications','Other')),
  status varchar(15) not null default 'Available' check (status in ('Available','Deployed','Off duty')),
  incident_id int references incidents(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists resources (
  id serial primary key,
  name varchar(100) not null,
  category varchar(20) not null check (category in ('Food','Water','Medical','Shelter','Equipment','Fuel')),
  quantity int not null default 0 check (quantity >= 0),
  unit varchar(20) not null default 'units',
  location varchar(120),
  min_level int not null default 0 check (min_level >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists activity_log (
  id serial primary key,
  message text not null,
  created_at timestamptz not null default now()
);

create index if not exists idx_incidents_status on incidents(status);
create index if not exists idx_volunteers_incident on volunteers(incident_id);

-- Sample data (only inserted when the tables are empty)
do $$
begin
  if not exists (select 1 from incidents) then
    insert into incidents (title, type, severity, status, location, reporter_name, reporter_phone, description, created_at) values
      ('River overflow near the main bridge', 'Flood', 'Critical', 'In progress', 'Riverside District, Block C', 'Control room', '0300-1111111', 'Water level above the road. About 40 families need evacuation.', now() - interval '35 minutes'),
      ('Warehouse fire, industrial zone', 'Fire', 'High', 'Verified', 'Industrial Area, Plot 14', 'Fire station 2', '0300-2222222', 'Fire spreading to the next building. Road access from the east side only.', now() - interval '2 hours'),
      ('Landslide blocking hill road', 'Landslide', 'Medium', 'Reported', 'North Ridge Road, km 7', 'Local resident', '0300-3333333', 'One lane blocked. No injuries reported.', now() - interval '5 hours'),
      ('Roof collapse after storm', 'Storm', 'Low', 'Resolved', 'Old Market Street', 'Shop owner', '0300-4444444', 'Area cordoned off and cleared.', now() - interval '1 day');
    insert into shelters (name, location, capacity, occupied, contact) values
      ('City Public School Shelter', 'Riverside District', 200, 148, 'Coordinator: 0311-1000001'),
      ('Community Hall', 'Old Market', 120, 35, 'Coordinator: 0311-1000002'),
      ('Sports Complex', 'North Ridge', 300, 295, 'Coordinator: 0311-1000003');
    insert into volunteers (name, phone, skill, status, incident_id) values
      ('Ayesha Khan', '0300-5550001', 'Medical', 'Deployed', 1),
      ('Bilal Ahmed', '0300-5550002', 'Search & rescue', 'Deployed', 1),
      ('Sara Malik', '0300-5550003', 'Logistics', 'Available', null),
      ('Usman Tariq', '0300-5550004', 'Transport', 'Available', null);
    insert into resources (name, category, quantity, unit, location, min_level) values
      ('Drinking water', 'Water', 1800, 'litres', 'Central warehouse', 1000),
      ('Food packs', 'Food', 420, 'packs', 'Central warehouse', 500),
      ('First aid kits', 'Medical', 65, 'kits', 'Medical store', 40),
      ('Tents', 'Shelter', 38, 'tents', 'Central warehouse', 50),
      ('Life jackets', 'Equipment', 90, 'pieces', 'Rescue depot', 60),
      ('Diesel', 'Fuel', 600, 'litres', 'Fuel depot', 300);
    insert into activity_log (message) values ('System set up with sample data');
  end if;
end $$;
