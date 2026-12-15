#!/usr/bin/env bash
set -eu
git init -q -b main
git config user.email fixture@example.com
git config user.name "Fixture Dev"
git config commit.gpgsign false
mkdir -p src/features/profile
cat > package.json <<'EOF'
{ "name": "profile-app", "private": true, "type": "module", "dependencies": { "react": "19.0.0" } }
EOF
cat > src/features/profile/index.js <<'EOF'
export {};
EOF
git add -A && git commit -qm "chore: initial app"
git checkout -q -b feat/profile
cat > src/features/profile/ProfileCard.jsx <<'EOF'
import { useEffect, useState } from 'react';

// ===== Helpers =====

// format full name
function formatFullName(first, last) {
  return `${first} ${last}`.trim();
}

export function ProfileCard({ user }) {
  const [fullName, setFullName] = useState('');
  const [draftBio, setDraftBio] = useState(user.bio);
  const [width, setWidth] = useState(window.innerWidth);

  useEffect(() => {
    setFullName(formatFullName(user.firstName, user.lastName));
  }, [user.firstName, user.lastName]);

  useEffect(() => {
    setDraftBio(user.bio);
  }, [user.id]);

  useEffect(() => {
    const onResize = () => setWidth(window.innerWidth);
    window.addEventListener('resize', onResize);
    return () => window.removeEventListener('resize', onResize);
  }, []);

  // TODO: handle avatar upload
  // const avatar = await uploadAvatar(file);

  // Safari fires blur before click on this field, so save on mousedown.
  const onSaveMouseDown = () => user.onSave(draftBio);

  return (
    <section data-wide={width > 768}>
      <h2>{fullName}</h2>
      <textarea value={draftBio} onChange={(e) => setDraftBio(e.target.value)} />
      <button onMouseDown={onSaveMouseDown}>Save</button>
    </section>
  );
}
EOF
cat > src/features/profile/index.js <<'EOF'
export { ProfileCard } from './ProfileCard.jsx';
EOF
git add -A && git commit -qm "feat(profile): add profile card"
