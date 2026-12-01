<?php

namespace App\Policies;

use App\Models\User;
use App\Modules\Reports\Models\UserBuild;

class UserBuildPolicy
{
    public function view(User $user, UserBuild $build): bool
    {
        return $build->user_id === $user->id || (bool) $build->is_public;
    }

    public function update(User $user, UserBuild $build): bool
    {
        return $build->user_id === $user->id;
    }

    public function delete(User $user, UserBuild $build): bool
    {
        return $build->user_id === $user->id;
    }
}
