create table pokemon_species (
    species_id text primary key not null,
    name text not null,
    introduced_generation integer not null check (introduced_generation >= 1)
);

create table pokemon_forms (
    form_id text primary key not null,
    species_id text not null,
    name text not null,
    introduced_generation integer not null check (introduced_generation >=1),
    is_default integer not null check (is_default in (0,1)),
    foreign key (species_id) references pokemon_species (species_id) on delete restrict
);

create unique index unique_is_default
on pokemon_forms (species_id)
where is_default = 1;