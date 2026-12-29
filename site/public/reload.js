// Loads the page again if one of its scripts or styles is missing, which happens for a few seconds after a deploy.
//
// Some of Cloudflare's locations then have the new version of the site and others the old one. A page can come from one and ask
// for its scripts at the other, which hasn't got them. So the page is loaded again every two seconds until they match, for up to 20
// seconds. When that began is kept in the page's own history entry, which lasts through a reload.
//
// This has to run before anything that can be missing is asked for. Its own address has no version in it, so it is in both.
{
  const { missing, ...rest } = history.state || {},
    state = Object.keys(rest).length ? rest : null;
  if (missing) history.replaceState(state, ''); // the map has its own use for this
  let waiting;
  addEventListener(
    'error',
    ({ target: t }) => {
      if (waiting || !(t.src || t.href || '').startsWith(location.origin + '/v/')) return;
      const now = Date.now(),
        began = now - missing < 60000 ? missing : now;
      if (now - began > 20000) return;
      waiting = true;
      history.replaceState({ ...state, missing: began }, '');
      setTimeout(() => location.reload(), 2000);
    },
    true,
  );
}
