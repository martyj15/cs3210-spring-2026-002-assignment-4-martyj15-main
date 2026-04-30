# Conversation Log — Assignment 4 (fam.pl)

## Overview
This conversation covered the implementation of family relationship rules in Prolog for Assignment 4, porting the same family tree from Assignment 3 (Racket) into SWI-Prolog.

---

## Background
Assignment 3 implemented family relationship functions in Racket using a personal family tree (Martin/Maria lineage). Assignment 4 is the same task, rewritten in Prolog using SWI-Prolog.

---

## Family Tree
The family tree used is:
- **Martin & Maria** are parents of: Lupita, David, MartinJr
- **Lupita** is a parent of: Sofia, Emmanuel, Isabela
- **David** is a parent of: Camila

**Females:** Maria, Lupita, Sofia, Isabela, Camila  
**Males:** Martin, MartinJr, David, Emmanuel

---

## Rules Implemented

### Starter Rules (provided)
| Rule | Description |
|---|---|
| `child(Child, Parent)` | Child is a child of Parent |
| `son(Son, Parent)` | Son is male and a child of Parent |
| `daughter(Daughter, Parent)` | Daughter is female and a child of Parent |
| `father(Father, Child)` | Father is male and a parent of Child |
| `mother(Mother, Child)` | Mother is female and a parent of Child |

### Added Rules
| Rule | Description |
|---|---|
| `sibling(P1, P2)` | P1 and P2 share at least one parent and are not the same person |
| `brother(P1, P2)` | P1 is male and a sibling of P2 |
| `sister(P1, P2)` | P1 is female and a sibling of P2 |
| `niece(P1, P2)` | P1 is female and a child of a sibling of P2 |
| `nephew(P1, P2)` | P1 is male and a child of a sibling of P2 |
| `aunt(P1, P2)` | P1 is female and a sibling of a parent of P2 |
| `uncle(P1, P2)` | P1 is male and a sibling of a parent of P2 |

---

## Key Design Decisions

### Bug Fix: `brother` Rule
The starter code had a bug in the `brother` rule:
```prolog
% Buggy starter version
brother(Person1, Person2) :-
    sibling(Person1, Person2),
    \+ female(Person1),
    \+ female(Person2),  % <-- incorrect, a brother can have a sister
    Person1 \= Person2.
```
This was fixed to only require that Person1 is male:
```prolog
% Fixed version
brother(Person1, Person2) :-
    sibling(Person1, Person2),
    \+ female(Person1).
```

### Duplicate Results Fix
Because Martin and Maria are **both** parents of Lupita, David, and MartinJr, a naive `sibling` rule would return duplicate results — once per shared parent. For example, `sibling(david, lupita)` would succeed twice.

This was resolved using `distinct/2` from SWI-Prolog's built-in `library(aggregate)`:
```prolog
:- use_module(library(aggregate)).

sibling(Person1, Person2) :-
    distinct(Person1-Person2, (
        parent(Parent, Person1),
        parent(Parent, Person2),
        Person1 \= Person2
    )).
```
`distinct/2` tracks which `Person1-Person2` pairs have already been returned and skips any duplicates. Since all other rules (`brother`, `sister`, `niece`, etc.) are built on top of `sibling`, they are automatically duplicate-free as well.

### Family Tree Scope
Spouses (e.g., Ramiro, Edith) are not modeled in the tree, consistent with Assignment 3. Only blood relationships within the defined parent/child facts are represented.

---

## How Prolog Differs from Racket
| Aspect | Racket (Assignment 3) | Prolog (Assignment 4) |
|---|---|---|
| Style | Functional — explicit list operations | Declarative — rules + unification |
| Listing results | `siblings-of` returns a list | `sibling(X, lupita)` enumerates via backtracking |
| Checking | `(sibling? 'lupita 'david)` → `#t/#f` | `sibling(lupita, david).` → `true/false` |
| Deduplication | `remove-duplicates` on lists | `distinct/2` from `library(aggregate)` |

---

## Example Queries
```prolog
parent(martin, lupita).          % true
parent(lupita, emmanuel).        % true
mother(X, lupita).               % X = maria
father(X, david).                % X = martin
sibling(lupita, david).          % true
sibling(X, lupita).              % X = david ; X = martinjr
brother(david, lupita).          % true
sister(lupita, david).           % true
aunt(lupita, camila).            % true
uncle(david, sofia).             % true
uncle(martinjr, sofia).          % true
niece(sofia, david).             % true
niece(camila, lupita).           % true
nephew(emmanuel, david).         % true
```
