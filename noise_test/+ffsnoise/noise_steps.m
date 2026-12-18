function steps=noise_steps(cfg)
if nargin==0
    steps=struct('effect','Smear','times',1,'grid',10,'tiles',0,'radius',60,'seed',42,'main',10,'sub',5,'strength',13,'spiralRadius',500,'originX',500.5,'originY',500.5);
elseif isfield(cfg,'steps')
    steps=reshape(cfg.steps,1,[]);
    if ~isfield(steps,'originX'), [steps.originX]=deal(500.5); end
    if ~isfield(steps,'originY'), [steps.originY]=deal(500.5); end
    if ~isfield(steps,'main'), [steps.main]=deal(10); end
    if ~isfield(steps,'sub'), [steps.sub]=deal(5); end
    if ~isfield(steps,'spiralRadius'), [steps.spiralRadius]=deal(0); end
    if ~isfield(steps,'strength'), [steps.strength]=deal(13); end
else
    a=ffsnoise.noise_steps(); a.radius=cfg.smear_distance_px; a.seed=cfg.seed;
    b=a; b.effect='Grid'; b.grid=cfg.grid_per_side; b.tiles=cfg.tiles_requested_zero_means_all;
    options={a,b,[b a],[a b]};
    steps=options{cfg.mode};
end
end
