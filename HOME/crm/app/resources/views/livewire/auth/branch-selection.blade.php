<main>
    <h1>Seleccionar sucursal</h1>
    <p>Seleccione el contexto de trabajo de CRM Servicio.</p>

    @error('selectedBranchId')
        <p role="alert">{{ $message }}</p>
    @enderror

    <form wire:submit="confirm">
        <label for="selectedBranchId">Sucursal</label>
        <select id="selectedBranchId" wire:model="selectedBranchId" required>
            <option value="">Seleccione una opción</option>
            @foreach ($branches as $branch)
                <option value="{{ $branch['BRANCH_ID'] }}">
                    {{ $branch['BCH_NAME'] }}
                </option>
            @endforeach
        </select>
        <button type="submit">Continuar</button>
    </form>
</main>
