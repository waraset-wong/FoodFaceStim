function donor=ffs_pair(groups,seed)
% A permutation without fixed points in each group. No change to trial RNG.
stream=RandStream('mt19937ar','Seed',seed);
donor=zeros(size(groups));
for g=unique(groups(:))'
    ix=find(groups==g);
    assert(numel(ix)>=2,'Need at least two noise sources per group');
    j=ix(randperm(stream,numel(ix)));
    while any(j(:)==ix(:)), j=ix(randperm(stream,numel(ix))); end
    donor(ix)=j;
end
assert(all(donor(:)>0) && all(donor(:)~=(1:numel(groups))'));
assert(isequal(groups(donor),groups));
end
