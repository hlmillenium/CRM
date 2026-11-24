<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

final class SysGroup extends Model
{
    protected $table = 'SYS_GROUPS';

    protected $primaryKey = 'GROUP_ID';

    public $incrementing = true;

    protected $keyType = 'int';

    public $timestamps = false;

    protected $guarded = [];
}
