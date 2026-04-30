:- use_module(library(aggregate)).

% Family Relationship Rules

child(Child, Parent) :- parent(Parent, Child).

son(Son, Parent) :- parent(Parent, Son), \+ female(Son).

daughter(Daughter, Parent) :- parent(Parent, Daughter), female(Daughter).

father(Father, Child) :- parent(Father, Child), \+ female(Father).

mother(Mother, Child) :- parent(Mother, Child), female(Mother).

% sibling: Person1 and Person2 share at least one parent and are not the same person.
% distinct/2 prevents duplicate solutions when siblings share multiple parents.
sibling(Person1, Person2) :-
    distinct(Person1-Person2, (
        parent(Parent, Person1),
        parent(Parent, Person2),
        Person1 \= Person2
    )).

% brother: Person1 is a brother of Person2 if Person1 is male and a sibling of Person2
brother(Person1, Person2) :-
    sibling(Person1, Person2),
    \+ female(Person1).

% sister: Person1 is a sister of Person2 if Person1 is female and a sibling of Person2
sister(Person1, Person2) :-
    sibling(Person1, Person2),
    female(Person1).

% niece: Person1 is a niece of Person2 if Person1 is female and a child of a sibling of Person2
niece(Person1, Person2) :-
    sibling(Sibling, Person2),
    parent(Sibling, Person1),
    female(Person1).

% nephew: Person1 is a nephew of Person2 if Person1 is male and a child of a sibling of Person2
nephew(Person1, Person2) :-
    sibling(Sibling, Person2),
    parent(Sibling, Person1),
    \+ female(Person1).

% aunt: Person1 is an aunt of Person2 if Person1 is female and a sibling of a parent of Person2
aunt(Person1, Person2) :-
    parent(Parent, Person2),
    sibling(Person1, Parent),
    female(Person1).

% uncle: Person1 is an uncle of Person2 if Person1 is male and a sibling of a parent of Person2
uncle(Person1, Person2) :-
    parent(Parent, Person2),
    sibling(Person1, Parent),
    \+ female(Person1).


% Family Facts
% parent(Parent, Child).

parent(martin, lupita).
parent(martin, david).
parent(martin, martinjr).

parent(maria, lupita).
parent(maria, david).
parent(maria, martinjr).

parent(lupita, sofia).
parent(lupita, emmanuel).
parent(lupita, isabela).

parent(david, camila).

female(maria).
female(lupita).
female(sofia).
female(isabela).
female(camila).


% Example Queries:
% parent(martin, lupita).          --> true
% parent(lupita, emmanuel).        --> true
% mother(X, lupita).               --> X = maria
% father(X, david).                --> X = martin
% sibling(lupita, david).          --> true
% sibling(X, lupita).              --> X = david ; X = martinjr
% brother(david, lupita).          --> true
% sister(lupita, david).           --> true
% aunt(lupita, camila).            --> true
% uncle(david, sofia).             --> true
% uncle(martinjr, sofia).          --> true
% niece(sofia, david).             --> true
% niece(camila, lupita).           --> true
% nephew(emmanuel, david).         --> true
